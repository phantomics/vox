;;;; protocol.lisp

(in-package #:vox)

;;; Statuses, failure codes, and effect classes (VOX-D8, VOX-D17, VOX-D18)

(defparameter *terminal-statuses* '(:succeeded :failed :refused :cancelled :skipped :unknown)
  "The statuses with which a word ends (VOX-D17). :refused means the word is known not to have
run; :unknown, that it may have run, wholly or in part, and no completion can say which.")

(defparameter *failure-codes*
  '(:unknown-operation :invalid-payload :unauthorized :deadline-exceeded :call-cycle
    :handler-error :internal)
  "The closed vocabulary of public failure codes, after gRPC's status codes, which grows only by
decision (VOX-D8).")

(defparameter *effect-classes* '(:safe :idempotent :effecting)
  "The effect classes an operation may declare (VOX-D18). An operation that declares none is
:effecting.")

(defparameter *default-deadline* 10
  "The seconds after its submission by which a word must start, when its submitter sets no
deadline (VOX-D19).")

(defparameter *identifier-retention* 1800
  "The seconds for which an endpoint remembers a word's identifier, when its operation suppresses
duplicates without saying for how long (VOX-D17).")

;;; Deadlines (VOX-D19). Within one image a deadline is a moment of the image's internal real
;;; time; how one is written on the wire is settled with the word's fields (VOX-O11).

(defun deadline-after (seconds)
  "The deadline SECONDS from now."
  (+ (get-internal-real-time) (ceiling (* seconds internal-time-units-per-second))))

(defun deadline-passed-p (deadline)
  "True if DEADLINE, which may be NIL for none, has passed."
  (and deadline (>= (get-internal-real-time) deadline)))

(defun seconds-until (deadline)
  "The seconds left before DEADLINE, zero if it has passed, or NIL if DEADLINE is NIL."
  (and deadline
       (max 0 (/ (- deadline (get-internal-real-time)) internal-time-units-per-second))))

;;; Words (VOX-D6)

(defclass word ()
  ((id :initform nil :accessor word-id
       :documentation "The identifier its submitting endpoint assigns when it is submitted: an
integer, unique among the words that endpoint has submitted while it lives (VOX-D17).")
   (operation :initarg :operation :reader word-operation
              :documentation "The keyword naming the operation, resolved through the serving
endpoint's table.")
   (payload :initarg :payload :initform nil :reader word-payload
            :documentation "The Datum payload, copied when the word is submitted (VOX-D4).")
   (buffers :initarg :buffers :initform nil :reader word-buffers
            :documentation "References to exchange buffers, passed through unchanged.")
   (deadline :initarg :deadline :initform nil :reader word-deadline
             :documentation "The moment by which the word must start, and at which its caller
stops waiting for it, or NIL for the default the carrier gives when it is submitted (VOX-D19).")
   (authority :initarg :authority :initform nil :reader word-authority
              :documentation "The Datum authority the submitter presents, or NIL for none
(VOX-D20).")
   (flags :initarg :flags :initform nil :accessor word-flags
          :documentation "Keywords flagging the word, :chain first among them, which a carrier
sets on each word of a chain but the last when the chain is submitted (VOX-D10)."))
  (:documentation "A Vox word: work an endpoint asks another to do, carried by a carrier
(VOX-D6)."))

(defun make-word (operation payload &key buffers deadline authority chain)
  "Make a word asking for OPERATION, a keyword, on PAYLOAD. DEADLINE is a moment made by
DEADLINE-AFTER; AUTHORITY is Datum the serving endpoint may require (VOX-D20); CHAIN flags the
word as chained to the one after it (VOX-D10)."
  (check-type operation keyword)
  (check-type buffers list)
  (check-type deadline (or null integer))
  (make-instance 'word :operation operation :payload payload :buffers buffers
                       :deadline deadline :authority authority
                       :flags (when chain (list :chain))))

(defun word-chained-p (word)
  "True if WORD is chained to the word after it."
  (and (member :chain (word-flags word)) t))

(defun word-plist (word)
  "WORD's fields as a plist, for people."
  (list :id (word-id word) :operation (word-operation word) :payload (word-payload word)
        :buffers (word-buffers word) :deadline (word-deadline word)
        :authority (word-authority word) :flags (word-flags word)))

(defmethod print-object ((word word) stream)
  (print-unreadable-object (word stream :type t)
    (let ((*print-length* 8) (*print-level* 3) (*print-circle* t))
      (format stream "~s" (word-plist word)))))

;;; Completions (VOX-D6, VOX-D7). A completion is resolved once, by whichever writes it first;
;;; the carrier moves its outcome into the object the submitter holds as soon as it is written.

(defclass completion ()
  ((word :initarg :word :reader completion-word
         :documentation "The word it completes.")
   (carrier :initarg :carrier :initform nil :reader completion-carrier
            :documentation "The carrier to which the word was submitted.")
   (deadline :initarg :deadline :initform nil :reader completion-deadline
             :documentation "The word's deadline, as the carrier gave it (VOX-D19).")
   (entry :initarg :entry :initform nil :accessor completion-entry
          :documentation "What the carrier keeps of the word while it is outstanding.")
   (status :initform nil :reader completion-status
           :documentation "One of *TERMINAL-STATUSES*, or NIL while the word has not ended.")
   (result :initform nil :reader completion-result
           :documentation "The result payload, if the word succeeded.")
   (effect :initform nil :reader completion-effect
           :documentation "The effect class of the word's operation, or NIL if the serving
endpoint has no such operation (VOX-D18).")
   (detail :initform nil :reader completion-detail
           :documentation "The Datum error detail, if the word did not succeed (VOX-D8).")
   (lock :initform (bt2:make-lock :name "Vox completion") :reader completion-lock)
   (resolved :initform (bt2:make-condition-variable :name "Vox completion resolved")
             :reader completion-condition-variable))
  (:documentation "The outcome of a word, written by the carrier as soon as the word ends."))

(defmethod print-object ((completion completion) stream)
  (print-unreadable-object (completion stream :type t :identity t)
    (format stream "~s ~s" (word-operation (completion-word completion))
            (or (completion-status completion) :pending))))

(defun resolve-completion (completion status &key result effect detail)
  "Resolve COMPLETION with STATUS, RESULT, EFFECT, and DETAIL, and wake whoever waits on it.
Return true if this call resolved it, or NIL if it was already resolved."
  (assert (member status *terminal-statuses*))
  (bt2:with-lock-held ((completion-lock completion))
    (unless (completion-status completion)
      (setf (slot-value completion 'result) result
            (slot-value completion 'effect) effect
            (slot-value completion 'detail) detail
            (slot-value completion 'status) status)
      (bt2:condition-broadcast (completion-condition-variable completion))
      t)))

;;; Call contexts (VOX-D19, VOX-D20)

(defstruct (call-context (:constructor make-call-context
                             (&key submitter authority deadline path word)))
  "What a serving endpoint knows of the call a handler serves."
  (submitter nil :read-only t)
  (authority nil :read-only t)
  (deadline nil :read-only t)
  (path nil :read-only t)
  (word nil :read-only t))

(setf (documentation 'call-context-submitter 'function)
      "The endpoint that submitted the word, as the carrier names it."
      (documentation 'call-context-authority 'function)
      "The authority the word presents (VOX-D20)."
      (documentation 'call-context-deadline 'function)
      "The word's deadline (VOX-D19)."
      (documentation 'call-context-path 'function)
      "The endpoints the call has passed through (VOX-D19)."
      (documentation 'call-context-word 'function)
      "The word being served, as the serving endpoint received it: its payload and authority
copied, so that an authorization method may decide by the object, session, or buffers it names
(VOX-D20).")

(defvar *call-context* nil
  "The call context of the word whose handler is running, or NIL outside a handler.")

(defun vox-context ()
  "The call context of the word whose handler is running, or NIL outside a handler (VOX-D20)."
  *call-context*)
