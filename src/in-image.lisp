;;;; in-image.lisp

(in-package #:vox)

;;; The in-image carrier (VOX-D7, VOX-D9, VOX-D10, VOX-D19). Words cross within one image: their
;;; payloads are copied on the submitting thread, and the serving endpoint's workers take them
;;; from its queue in chains and serve them. Admission is the carrier's own count of places in
;;; its submission queue and of places reserved for completions, kept under its lock; a
;;; submission place is held until a worker takes the word, and a completion place until the
;;; word's completion is written into the completion the submitter holds.

(defclass in-image-carrier (carrier)
  ((capacity :initarg :capacity :reader carrier-capacity
             :documentation "The most words waiting in its submission queue.")
   (completion-capacity :initarg :completion-capacity :reader carrier-completion-capacity
                        :documentation "The most words admitted whose completions are unwritten.")
   (chain-limit :initarg :chain-limit :reader carrier-chain-limit
                :documentation "The most words in a chain (VOX-D10).")
   (immediate :initarg :immediate :reader carrier-immediate-p
              :documentation "True if each word is served on the submitting thread before
VOX-SUBMIT returns, for functional tests only (VOX-D9).")
   (queued :initform 0 :accessor carrier-queued)
   (outstanding :initform 0 :accessor carrier-outstanding)
   (lock :initform (bt2:make-lock :name "Vox in-image carrier") :reader carrier-lock)
   (space :initform (bt2:make-condition-variable :name "Vox carrier space")
          :reader carrier-space))
  (:documentation "A carrier between two endpoints in one image: a bounded queue pair served by
the serving endpoint's workers (VOX-D9)."))

(defun make-in-image-carrier (&key client server (capacity 256) (completion-capacity 256)
                                   (chain-limit 64) immediate)
  "Make an in-image carrier by which CLIENT submits words for SERVER to serve, with CAPACITY places
in its submission queue, COMPLETION-CAPACITY places for completions, and chains of at most
CHAIN-LIMIT words. If IMMEDIATE is true, each word is served on the submitting thread, for
functional tests only."
  (check-type client endpoint)
  (check-type server endpoint)
  (check-type capacity (integer 1))
  (check-type completion-capacity (integer 1))
  (check-type chain-limit (integer 1))
  (when (> chain-limit (min capacity completion-capacity))
    (error "A chain of ~d words could never be admitted to ~d places for words and ~d for ~
            completions." chain-limit capacity completion-capacity))
  (make-instance 'in-image-carrier :client client :server server :capacity capacity
                                   :completion-capacity completion-capacity
                                   :chain-limit chain-limit :immediate (and immediate t)))

;;; Entries: what the carrier keeps of a word while it is outstanding.

(defstruct (entry (:constructor make-entry (word completion)))
  (word nil :read-only t)
  (completion nil :read-only t)
  (received nil)
  (payload nil)
  (context nil)
  (state :queued)
  (reserved nil))

(defun prepare-entry (carrier word parent default-deadline)
  "An entry for WORD, submitted through CARRIER within the call PARENT, if any, numbered by the
submitting endpoint if it has no identifier, and given a deadline: its own or DEFAULT-DEADLINE,
and no later than PARENT's (VOX-D17, VOX-D19)."
  (unless (word-id word)
    (setf (word-id word) (next-word-id (carrier-client carrier))))
  (let* ((deadline (let ((own (or (word-deadline word) default-deadline))
                         (bound (and parent (call-context-deadline parent))))
                     (if bound (min own bound) own)))
         (completion (make-instance 'completion :word word :carrier carrier :deadline deadline))
         (entry (make-entry word completion)))
    (setf (completion-entry completion) entry
          (entry-context entry)
          (make-call-context :submitter (carrier-client carrier) :deadline deadline :word word
                             :path (let ((path (and parent (call-context-path parent))))
                                     (append path
                                             (remove-if (lambda (endpoint)
                                                          (member endpoint path))
                                                        (remove-duplicates
                                                         (list (carrier-client carrier)
                                                               (carrier-server carrier))))))))
    entry))

(defun entry-effect (carrier entry)
  "The effect class of ENTRY's operation at CARRIER's serving endpoint, or NIL."
  (let ((operation (find-operation (carrier-server carrier) (word-operation (entry-word entry)))))
    (and operation (operation-effect operation))))

(defun finish (carrier entry status &rest outcome &key result detail effect)
  "Resolve ENTRY's completion with STATUS and OUTCOME, releasing its completion place. True if
this call resolved it."
  (declare (ignore result detail effect))
  (when (apply #'resolve-completion (entry-completion entry) status outcome)
    (bt2:with-lock-held ((carrier-lock carrier))
      (setf (entry-state entry) :done)
      (when (entry-reserved entry)
        (setf (entry-reserved entry) nil)
        (decf (carrier-outstanding carrier))
        (bt2:condition-broadcast (carrier-space carrier))))
    t))

(defun skip-detail (word ended-by)
  "The detail of WORD, skipped because the word numbered ENDED-BY ended its chain (VOX-D10)."
  (outcome-detail word :ended-by ended-by))

;;; Receipt (VOX-D4, VOX-D5, VOX-DRAFT-foundation-log-D9). A chain is received whole: if any of
;;; its words is refused, none runs.

(defun receive-authority (server word)
  "WORD's authority as SERVER receives it, and NIL; or NIL and the refusal's detail if the
authority is not Datum (VOX-D20)."
  (handler-case (values (copy-datum (word-authority word) (endpoint-registry server)
                                    :profile (endpoint-profile server) :unresolved :descriptor)
                        nil)
    (datum-error ()
      (values nil (failure-detail server word :unauthorized)))))

(defun received-word (word payload authority deadline)
  "WORD as the serving endpoint receives it: a word of its own, with the PAYLOAD and AUTHORITY
received, the DEADLINE given, and its own list of WORD's buffer references, which pass through
unchanged, so that nothing the serving side reads is the submitter's (VOX-D4,
VOX-DRAFT-foundation-log-D15)."
  (let ((received (make-instance 'word :operation (word-operation word) :payload payload
                                       :buffers (copy-list (word-buffers word))
                                       :deadline deadline :authority authority
                                       :flags (copy-list (word-flags word)))))
    (setf (word-id received) (word-id word))
    received))

(defun receive-chain (carrier entries)
  "Copy each entry's payload and authority as the serving endpoint receives them. If one is
refused, resolve it :refused and every other entry :skipped, and return false; otherwise true."
  (let ((server (carrier-server carrier)))
    (dolist (entry entries t)
      (let ((word (entry-word entry)))
        (multiple-value-bind (payload refusal) (receive-payload server word)
          (multiple-value-bind (authority authority-refusal)
              (if refusal (values nil nil) (receive-authority server word))
            (let ((refusal (or refusal authority-refusal)))
              (when refusal
                (finish carrier entry :refused :detail refusal :effect (entry-effect carrier entry))
                (dolist (other entries)
                  (unless (eq other entry)
                    (finish carrier other :skipped
                            :detail (skip-detail (entry-word other) (word-id word))
                            :effect (entry-effect carrier other))))
                (return nil)))
            (let* ((context (entry-context entry))
                   (received (received-word word payload authority
                                            (call-context-deadline context))))
              (setf (entry-payload entry) payload
                    (entry-received entry) received
                    (entry-context entry)
                    (make-call-context :submitter (call-context-submitter context)
                                       :authority authority
                                       :deadline (call-context-deadline context)
                                       :path (call-context-path context)
                                       :word received)))))))))

;;; Running (VOX-D9, VOX-D10, VOX-D17)

(defun start-entry (carrier entry)
  "Mark ENTRY as started, unless it was cancelled. True if it was started."
  (bt2:with-lock-held ((carrier-lock carrier))
    (when (eq (entry-state entry) :queued)
      (setf (entry-state entry) :running)
      t)))

(defun run-entry (carrier entry)
  "Serve ENTRY's word, unless it was cancelled, and resolve its completion. Return its status."
  (if (start-entry carrier entry)
      (multiple-value-bind (status result detail effect)
          (serve-word-once (carrier-server carrier) (entry-received entry) (entry-payload entry)
                           (entry-context entry))
        (finish carrier entry status :result result :detail detail :effect effect)
        status)
      (completion-status (entry-completion entry))))

(defun run-chain (carrier entries)
  "Serve ENTRIES in order, on this thread. A word that does not succeed ends the chain, and each
word after it is :skipped, naming it (VOX-D10). If serving ends abnormally — by a condition that
is not an error, or a non-local exit from a handler — the word being served ends :unknown, since
it may have partly run, and the words after it :skipped, and the cause is noted as a failure of
the serving endpoint (VOX-D9)."
  (let ((tail entries)
        (ended-by nil)
        (normal nil)
        (lost nil))
    (unwind-protect
         (handler-bind ((serious-condition (lambda (condition) (setf lost condition))))
           (loop while tail
                 do (let ((entry (car tail)))
                      (if ended-by
                          (finish carrier entry :skipped
                                  :detail (skip-detail (entry-word entry) ended-by)
                                  :effect (entry-effect carrier entry))
                          (unless (eq (run-entry carrier entry) :succeeded)
                            (setf ended-by (word-id (entry-word entry))))))
                    (setf tail (cdr tail)))
           (setf normal t))
      (unless (or normal (null tail))
        (let* ((entry (car tail))
               (word (entry-word entry)))
          (when (finish carrier entry :unknown :detail (outcome-detail word)
                                               :effect (entry-effect carrier entry))
            (when lost
              (ignore-errors (note-failure (carrier-server carrier) word :internal lost))))
          (dolist (other (cdr tail))
            (finish carrier other :skipped :detail (skip-detail (entry-word other) (word-id word))
                                           :effect (entry-effect carrier other))))))))

;;; Admission (VOX-D7)

(defun admit (carrier count seconds)
  "Take COUNT places in CARRIER's submission queue and COUNT for completions, waiting at most
SECONDS for them to open. True if they were taken; otherwise none is."
  (let ((end (+ (get-internal-real-time) (ceiling (* seconds internal-time-units-per-second))))
        (lock (carrier-lock carrier)))
    (bt2:with-lock-held (lock)
      (loop
        (when (and (<= (+ (carrier-queued carrier) count) (carrier-capacity carrier))
                   (<= (+ (carrier-outstanding carrier) count)
                       (carrier-completion-capacity carrier)))
          (incf (carrier-queued carrier) count)
          (incf (carrier-outstanding carrier) count)
          (return t))
        (let ((left (- end (get-internal-real-time))))
          (when (<= left 0)
            (return nil))
          (bt2:condition-wait (carrier-space carrier) lock
                              :timeout (/ left internal-time-units-per-second)))))))

(defun release-queued (carrier count)
  "Release COUNT of CARRIER's submission places."
  (bt2:with-lock-held ((carrier-lock carrier))
    (decf (carrier-queued carrier) count)
    (bt2:condition-broadcast (carrier-space carrier))))

(defun admit-or-time-out (carrier entries timeout)
  "Admit ENTRIES to CARRIER whole, within TIMEOUT seconds and never past their deadline, or signal
VOX-TIMEOUT, with the restarts WAIT-AGAIN and ABORT. True if they were admitted, and NIL if the
submission was abandoned."
  (let ((first t))
    (loop
      (let ((seconds (let ((limits (remove nil
                                           (list (or timeout (and (not first) *default-deadline*))
                                                 (and first
                                                      (reduce #'min entries
                                                              :key (lambda (entry)
                                                                     (seconds-until
                                                                      (call-context-deadline
                                                                       (entry-context entry))))))))))
                       (reduce #'min limits))))
        (when (admit carrier (length entries) seconds)
          (dolist (entry entries)
            (setf (entry-reserved entry) t))
          (return t))
        (restart-case (error 'vox-timeout :waiting-for :admission :seconds seconds)
          (wait-again ()
            :report "Wait again for places in the carrier's queues."
            (setf first nil))
          (abort ()
            :report "Abandon the submission, queueing nothing, and return NIL."
            (return nil)))))))

;;; Workers and their supervisor (VOX-D9)

(defun start-worker (endpoint)
  (bt2:make-thread (lambda () (worker-main endpoint))
                   :name (format nil "Vox worker ~(~a~)" (endpoint-name endpoint))))

(defun ensure-workers (endpoint)
  "Start ENDPOINT's workers if none are running."
  (bt2:with-lock-held ((endpoint-lock endpoint))
    (unless (endpoint-workers endpoint)
      (setf (endpoint-workers endpoint)
            (loop repeat (endpoint-worker-count endpoint) collect (start-worker endpoint))))))

(defun worker-loop (endpoint)
  "Take chains from ENDPOINT's queue and serve them, until told to stop. Return true then."
  (loop
    (let ((item (lparallel.queue:pop-queue (endpoint-queue endpoint))))
      (when (eq item :stop)
        (return t))
      (destructuring-bind (carrier . entries) item
        (release-queued carrier (length entries))
        (run-chain carrier entries)))))

(defun worker-main (endpoint)
  "The body of a worker thread. A worker that ends other than by being stopped is replaced by its
supervisor, here its own last act, unless its endpoint is stopping (VOX-D9)."
  (let ((stopped nil))
    (unwind-protect
         (handler-case (setf stopped (worker-loop endpoint))
           (serious-condition () nil))
      (unless stopped
        (bt2:with-lock-held ((endpoint-lock endpoint))
          (setf (endpoint-workers endpoint)
                (remove (bt2:current-thread) (endpoint-workers endpoint)))
          (unless (endpoint-stopping endpoint)
            (push (start-worker endpoint) (endpoint-workers endpoint))))))))

(defun cancel-queued (endpoint)
  "Resolve every word still in ENDPOINT's queue :cancelled, and discard any stop left in it."
  (loop
    (multiple-value-bind (item presentp) (lparallel.queue:try-pop-queue (endpoint-queue endpoint))
      (unless presentp
        (return))
      (unless (eq item :stop)
        (destructuring-bind (carrier . entries) item
          (release-queued carrier (length entries))
          (dolist (entry entries)
            (when (bt2:with-lock-held ((carrier-lock carrier))
                    (when (eq (entry-state entry) :queued)
                      (setf (entry-state entry) :cancelled)
                      t))
              (finish carrier entry :cancelled :detail (outcome-detail (entry-word entry))
                                               :effect (entry-effect carrier entry)))))))))

(defun stop-endpoint (endpoint)
  "Stop ENDPOINT's workers, once each has finished the chain it is serving, and resolve the words
still queued for it :cancelled. A later submission starts its workers again. Return true."
  (let ((threads nil))
    (bt2:with-lock-held ((endpoint-lock endpoint))
      (setf (endpoint-stopping endpoint) t
            threads (endpoint-workers endpoint)
            (endpoint-workers endpoint) nil))
    (unwind-protect
         (progn
           (cancel-queued endpoint)
           (dolist (thread threads)
             (declare (ignore thread))
             (lparallel.queue:push-queue :stop (endpoint-queue endpoint)))
           (dolist (thread threads)
             (unless (eq thread (bt2:current-thread))
               (ignore-errors (bt2:join-thread thread))))
           (cancel-queued endpoint))
      (bt2:with-lock-held ((endpoint-lock endpoint))
        (setf (endpoint-stopping endpoint) nil)))
    t))

;;; Submitting and cancelling

(defun mark-chain (words)
  "Set the chain flag on each of WORDS but the last, and clear it on the last (VOX-D10)."
  (loop for (word . more) on words
        do (setf (word-flags word) (if more
                                       (adjoin :chain (word-flags word))
                                       (remove :chain (word-flags word))))))

(defmethod vox-submit ((carrier in-image-carrier) words &key timeout)
  (let* ((chainp (listp words))
         (words (if chainp words (list words))))
    (unless words
      (error "A chain holds at least one word."))
    (dolist (word words)
      (check-type word word))
    (unless (= (length words) (length (remove-duplicates words)))
      (error "A chain holds each word once."))
    (when (> (length words) (carrier-chain-limit carrier))
      (error "A chain of ~d words exceeds the carrier's limit of ~d (VOX-D10)."
             (length words) (carrier-chain-limit carrier)))
    (check-type timeout (or null (real 0)))
    (mark-chain words)
    (let* ((parent *call-context*)
           (default-deadline (deadline-after *default-deadline*))
           (entries (mapcar (lambda (word) (prepare-entry carrier word parent default-deadline))
                            words))
           (server (carrier-server carrier)))
      (cond ((or (carrier-immediate-p carrier)
                 (and parent (member server (call-context-path parent))))
             ;; Served on this thread before returning: immediate mode, or a call to an endpoint
             ;; already in the caller's call, which cannot wait for a worker its call holds
             ;; (VOX-D19).
             (when (receive-chain carrier entries)
               (run-chain carrier entries)))
            ((admit-or-time-out carrier entries timeout)
             (if (receive-chain carrier entries)
                 (progn (ensure-workers server)
                        (lparallel.queue:push-queue (cons carrier entries) (endpoint-queue server)))
                 (release-queued carrier (length entries))))
            (t (return-from vox-submit nil)))
      (if chainp
          (mapcar #'entry-completion entries)
          (entry-completion (first entries))))))

(defmethod cancel-word ((carrier in-image-carrier) completion)
  (let* ((entry (completion-entry completion))
         (word (completion-word completion)))
    (when (and entry
               (ignore-errors
                (authorize-cancellation (carrier-server carrier)
                                        (make-call-context :submitter (carrier-client carrier)
                                                           :authority (word-authority word))
                                        (entry-context entry)))
               (bt2:with-lock-held ((carrier-lock carrier))
                 (when (eq (entry-state entry) :queued)
                   (setf (entry-state entry) :cancelled)
                   t)))
      (finish carrier entry :cancelled :detail (outcome-detail word)
                                       :effect (entry-effect carrier entry)))))
