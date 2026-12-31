;;;; faults.lisp

(in-package #:vox)

;;; The fault-injecting carrier (VOX-0002, "Testing every carrier alike";
;;; VOX-DRAFT-foundation-log-D17, VOX-DRAFT-foundation-log-D18). It wraps another carrier, and
;;; injects into the words it forwards and the completions it delivers only the faults its
;;; FAULTS function asks for, so that tests of a carrier, or of what uses one, are deterministic.
;;; Injecting none, it is transparent. It behaves as a carrier that can lose words: a loss it
;;; detects ends the word :unknown at once, and a word whose completion has not arrived by its
;;; deadline and the carrier's grace ends :unknown then, a later completion being discarded.
;;;
;;; FAULTS is a function of a word returning a plist of faults, or NIL. A chain's faults of the
;;; word are its first word's; faults of the completion are each word's own.
;;;
;;;   :refuse-admission T      lost before admission: VOX-SUBMIT signals VOX-UNAVAILABLE
;;;   :drop-word T             lost in transit, detected: :unknown at once, never delivered
;;;   :lose-word T             lost in transit, silently: :unknown at deadline and grace
;;;   :delay-word D            delivered after D: seconds, or a function called first
;;;   :duplicate-word T        delivered twice
;;;   :drop-completion T       the completion lost after the word ran, detected: :unknown
;;;   :lose-completion T       the completion lost silently: :unknown at deadline and grace
;;;   :delay-completion D      the completion delivered after D
;;;   :duplicate-completion T  the completion delivered twice
;;;
;;; Words and completions are reordered by delaying some of them. END-PEER ends the serving
;;; peer: the words the carrier never delivered end :cancelled, the others :unknown, and later
;;; submissions signal VOX-UNAVAILABLE.

(defclass fault-carrier (carrier)
  ((inner :initarg :inner :reader fault-carrier-inner
          :documentation "The carrier it wraps, through which it delivers words.")
   (faults :initarg :faults :accessor fault-carrier-faults
           :documentation "A function of a word giving a plist of the faults to inject, or NIL.")
   (grace :initarg :grace :reader fault-carrier-grace
          :documentation "The seconds past a word's deadline that its completion is awaited.")
   (ended :initform nil :reader fault-carrier-ended-p
          :documentation "True once the serving peer has ended.")
   (records :initform '() :accessor fault-carrier-records)
   (lock :initform (bt2:make-lock :name "Vox fault carrier") :reader fault-carrier-lock))
  (:documentation "A carrier wrapping another, which injects the faults asked of it into the words
it forwards and the completions it delivers (VOX-DRAFT-foundation-log-D18)."))

(defun make-fault-carrier (&key inner faults (grace 1))
  "Make a carrier forwarding words through INNER, injecting the faults the function FAULTS gives
for each word, and awaiting a completion GRACE seconds past its word's deadline."
  (check-type inner carrier)
  (check-type faults (or null function))
  (check-type grace (real 0))
  (make-instance 'fault-carrier :inner inner :faults faults :grace grace
                                :client (carrier-client inner) :server (carrier-server inner)))

(defstruct (fault-record (:constructor make-fault-record (word completion faults)))
  "What the fault carrier keeps of a word: its completion, its faults, the inner completion once
it is delivered, and its state — :held until delivered, :delivered, :lost, :cancelled, or
:ended."
  (word nil :read-only t)
  (completion nil :read-only t)
  (faults nil :read-only t)
  (inner nil)
  (state :held))

(defun word-faults (carrier word)
  (let ((faults (fault-carrier-faults carrier)))
    (and faults (funcall faults word))))

(defun fault-delay (delay)
  "Wait for DELAY: a number of seconds, or a function called until it returns."
  (etypecase delay
    (null nil)
    (real (sleep delay))
    (function (funcall delay))))

(defun fault-limit (carrier record)
  "The moment after which RECORD's completion is no longer awaited: its deadline and the
carrier's grace."
  (+ (completion-deadline (fault-record-completion record))
     (ceiling (* (fault-carrier-grace carrier) internal-time-units-per-second))))

(defun fault-effect (carrier word)
  (let ((operation (find-operation (carrier-server carrier) (word-operation word))))
    (and operation (operation-effect operation))))

(defun end-record (carrier record status)
  "Resolve RECORD's completion with STATUS and no failure code: :unknown or :cancelled."
  (let ((word (fault-record-word record)))
    (resolve-completion (fault-record-completion record) status
                        :detail (outcome-detail word) :effect (fault-effect carrier word))))

(defun deliver-record (record)
  "Resolve RECORD's completion with the outcome of the inner completion."
  (let ((inner (fault-record-inner record)))
    (resolve-completion (fault-record-completion record) (completion-status inner)
                        :result (completion-result inner) :detail (completion-detail inner)
                        :effect (completion-effect inner))))

(defun spawn (name function)
  (bt2:make-thread function :name (format nil "Vox fault carrier ~a" name)))

(defun watch-record (carrier record)
  "Deliver RECORD's completion when the inner one arrives, with the faults of its completion, or
end it :unknown if none has arrived by the deadline and grace."
  (let* ((faults (fault-record-faults record))
         (outer (fault-record-completion record))
         (limit (fault-limit carrier record)))
    (cond ((getf faults :lose-completion)
           (wait-for-completion outer (seconds-until limit))
           (end-record carrier record :unknown))
          ((not (wait-for-completion (fault-record-inner record) (seconds-until limit)))
           (end-record carrier record :unknown))
          ((getf faults :drop-completion)
           (end-record carrier record :unknown))
          (t
           (fault-delay (getf faults :delay-completion))
           (if (deadline-passed-p limit)
               (end-record carrier record :unknown)
               (progn (deliver-record record)
                      (when (getf faults :duplicate-completion)
                        (deliver-record record))))))))

(defun completion-faulty-p (record)
  (let ((faults (fault-record-faults record)))
    (some (lambda (key) (getf faults key))
          '(:lose-completion :drop-completion :delay-completion :duplicate-completion))))

(defun forward-records (carrier records words timeout parent)
  "Deliver WORDS, whose RECORDS are given, through the inner carrier, as the submitter would have,
within the call PARENT; then deliver their completions, at once if they have arrived and no
fault is asked of them, and otherwise from a thread of their own. Return false if the inner
submission was abandoned."
  (let* ((inner (fault-carrier-inner carrier))
         (chainp (rest words))
         (first-faults (fault-record-faults (first records)))
         (completions (let ((*call-context* parent))
                        (vox-submit inner (if chainp words (first words)) :timeout timeout))))
    (unless completions
      (return-from forward-records nil))
    (let ((completions (if chainp completions (list completions))))
      (loop for record in records
            for completion in completions
            do (setf (fault-record-inner record) completion)
               (bt2:with-lock-held ((fault-carrier-lock carrier))
                 (when (eq (fault-record-state record) :held)
                   (setf (fault-record-state record) :delivered))))
      (when (getf first-faults :duplicate-word)
        (ignore-errors
         (let ((*call-context* parent))
           (vox-submit inner (if chainp words (first words)) :timeout timeout))))
      (dolist (record records t)
        (if (and (vox-resolved-p (fault-record-inner record))
                 (not (completion-faulty-p record)))
            (deliver-record record)
            (let ((record record))
              (spawn "watcher" (lambda () (watch-record carrier record)))))))))

(defun signal-unavailable (carrier)
  "Signal VOX-UNAVAILABLE for CARRIER, with the restarts WAIT-AGAIN and ABORT; return :again or
:abort, whichever is invoked."
  (restart-case (error 'vox-unavailable :carrier carrier)
    (wait-again ()
      :report "Try the submission again."
      :again)
    (abort ()
      :report "Abandon the submission, queueing nothing, and return NIL."
      :abort)))

(defmethod vox-submit ((carrier fault-carrier) words &key timeout)
  (let* ((chainp (listp words))
         (words (if chainp words (list words))))
    (unless words
      (error "A chain holds at least one word."))
    (dolist (word words)
      (check-type word word))
    (mark-chain words)
    (loop
      (let ((faults (word-faults carrier (first words))))
        (if (or (fault-carrier-ended-p carrier) (getf faults :refuse-admission))
            (when (eq (signal-unavailable carrier) :abort)
              (return nil))
            (return (submit-with-faults carrier words chainp faults timeout)))))))

(defun deliver-delayed (carrier records words faults timeout parent)
  "Wait for the delay FAULTS asks of WORDS, then deliver them, unless they were cancelled or the
peer ended meanwhile. If they cannot be delivered, their outcome is unknown to the submitter."
  (fault-delay (getf faults :delay-word))
  (when (bt2:with-lock-held ((fault-carrier-lock carrier))
          (eq (fault-record-state (first records)) :held))
    (handler-case (unless (forward-records carrier records words timeout parent)
                    (dolist (record records)
                      (end-record carrier record :unknown)))
      (error ()
        (dolist (record records)
          (end-record carrier record :unknown))))))

(defun submit-with-faults (carrier words chainp faults timeout)
  "Make WORDS' completions and records, then lose, delay, or deliver them as FAULTS asks."
  (let* ((parent *call-context*)
         (default-deadline (deadline-after *default-deadline*))
         (records
           (loop for word in words
                 for index from 0
                 collect (progn
                           (unless (word-id word)
                             (setf (word-id word) (next-word-id (carrier-client carrier))))
                           (let* ((deadline (let ((own (or (word-deadline word) default-deadline))
                                                  (bound (and parent
                                                              (call-context-deadline parent))))
                                              (if bound (min own bound) own)))
                                  (completion (make-instance 'completion :word word
                                                                         :carrier carrier
                                                                         :deadline deadline))
                                  (record (make-fault-record word completion
                                                             (if (zerop index)
                                                                 faults
                                                                 (word-faults carrier word)))))
                             (setf (completion-entry completion) record)
                             record))))
         (completions (mapcar #'fault-record-completion records)))
    (bt2:with-lock-held ((fault-carrier-lock carrier))
      (setf (fault-carrier-records carrier)
            (append records (remove-if (lambda (record)
                                         (vox-resolved-p (fault-record-completion record)))
                                       (fault-carrier-records carrier)))))
    (let ((normal nil))
      (unwind-protect
           (progn
             (cond ((getf faults :drop-word)
                    (dolist (record records)
                      (setf (fault-record-state record) :lost)
                      (end-record carrier record :unknown)))
                   ((getf faults :lose-word)
                    (dolist (record records)
                      (setf (fault-record-state record) :lost)
                      (let ((record record))
                        (spawn "timer"
                               (lambda ()
                                 (wait-for-completion (fault-record-completion record)
                                                      (seconds-until
                                                       (fault-limit carrier record)))
                                 (end-record carrier record :unknown))))))
                   ((getf faults :delay-word)
                    (spawn "courier"
                           (lambda ()
                             (deliver-delayed carrier records words faults timeout parent))))
                   ((not (forward-records carrier records words timeout parent))
                    (return-from submit-with-faults nil)))
             (setf normal t))
        (unless normal
          (bt2:with-lock-held ((fault-carrier-lock carrier))
            (setf (fault-carrier-records carrier)
                  (set-difference (fault-carrier-records carrier) records))))))
    (if chainp completions (first completions))))

(defmethod cancel-word ((carrier fault-carrier) completion)
  (let* ((record (completion-entry completion))
         (state (and record
                     (bt2:with-lock-held ((fault-carrier-lock carrier))
                       (let ((state (fault-record-state record)))
                         (when (eq state :held)
                           (setf (fault-record-state record) :cancelled))
                         state)))))
    (case state
      (:held (end-record carrier record :cancelled) t)
      (:delivered (when (vox-cancel (fault-record-inner record))
                    (end-record carrier record :cancelled)
                    t))
      (t nil))))

(defun end-peer (carrier)
  "End CARRIER's serving peer: the words it never delivered end :cancelled, since they did not
run, and those delivered without a completion :unknown; later submissions signal
VOX-UNAVAILABLE (VOX-DRAFT-foundation-log-D17)."
  (let ((records nil))
    (bt2:with-lock-held ((fault-carrier-lock carrier))
      (setf (slot-value carrier 'ended) t
            records (fault-carrier-records carrier)
            (fault-carrier-records carrier) '()))
    (dolist (record records t)
      (let ((state (bt2:with-lock-held ((fault-carrier-lock carrier))
                     (prog1 (fault-record-state record)
                       (setf (fault-record-state record) :ended)))))
        (end-record carrier record (if (eq state :held) :cancelled :unknown))))))
