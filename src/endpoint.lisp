;;;; endpoint.lisp

(in-package #:vox)

;;; Operations (VOX-D6, VOX-D18, VOX-D20, VOX-D21)

(defclass operation ()
  ((name :initarg :name :reader operation-name
         :documentation "The keyword a word names it by.")
   (handler :initarg :handler :reader operation-handler
            :documentation "A function of the payload, run with the word's call context bound.")
   (effect :initarg :effect :reader operation-effect
           :documentation "Its effect class: :safe, :idempotent, or :effecting (VOX-D18).")
   (payload-shape :initarg :payload-shape :reader operation-payload-shape
                  :documentation "The shape its payload must match, or NIL to take any Datum.")
   (result-shape :initarg :result-shape :reader operation-result-shape
                 :documentation "The shape its result must match, or NIL for any Datum.")
   (payload-descriptors-p :initarg :payload-descriptors-p :reader operation-payload-descriptors-p)
   (result-descriptors-p :initarg :result-descriptors-p :reader operation-result-descriptors-p)
   (authority :initarg :authority :reader operation-authority
              :documentation "The Datum token naming the authority it requires, or NIL for none
(VOX-D20).")
   (retention :initarg :retention :reader operation-retention
              :documentation "The seconds for which its endpoint remembers a word's identifier to
suppress duplicates, or NIL if it suppresses none (VOX-D17).")
   (documentation :initarg :documentation :reader operation-documentation))
  (:documentation "An entry in an endpoint's operation table: what a word may name, and what is
declared of it."))

(defmethod print-object ((operation operation) stream)
  (print-unreadable-object (operation stream :type t)
    (format stream "~s ~s" (operation-name operation) (operation-effect operation))))

(defun make-operation (name handler &key (effect :effecting) payload result authority
                                         suppress-duplicates documentation)
  "Make an operation named NAME, run by HANDLER, checking every declaration (VOX-D18, VOX-D20,
VOX-D21). SUPPRESS-DUPLICATES is NIL, T for *IDENTIFIER-RETENTION* seconds, or the seconds
themselves, and only an effecting operation may declare it."
  (check-type name keyword)
  (check-type handler function)
  (unless (member effect *effect-classes*)
    (error "The effect class ~s is not one of ~{~s~^, ~}." effect *effect-classes*))
  (when payload (check-shape payload))
  (when result (check-shape result))
  (when authority
    (handler-case (check-datum authority)
      (datum-error (condition)
        (error "An operation's required authority is Datum, and ~s is not: ~a"
               authority condition))))
  (when suppress-duplicates
    (unless (eq effect :effecting)
      (error "Only an effecting operation suppresses duplicates; ~s is ~s." name effect))
    (unless (or (eq suppress-duplicates t) (typep suppress-duplicates '(real (0))))
      (error "SUPPRESS-DUPLICATES is NIL, T, or a positive number of seconds, not ~s."
             suppress-duplicates)))
  (check-type documentation (or null string))
  (make-instance 'operation
                 :name name :handler handler :effect effect
                 :payload-shape payload :result-shape result
                 :payload-descriptors-p (shape-accepts-descriptors-p payload)
                 :result-descriptors-p (shape-accepts-descriptors-p result)
                 :authority authority
                 :retention (if (eq suppress-duplicates t)
                                *identifier-retention*
                                suppress-duplicates)
                 :documentation documentation))

;;; Endpoints (VOX-D5, VOX-D6, VOX-D11)

(defparameter *failures-kept* 64
  "How many failures an endpoint keeps as diagnostic detail, the latest first (VOX-D8).")

(defclass endpoint ()
  ((name :initarg :name :reader endpoint-name
         :documentation "A keyword naming the endpoint.")
   (registry :initarg :registry :reader endpoint-registry
             :documentation "The packages whose symbols it resolves when it receives a value
(VOX-D5).")
   (profile :initarg :profile :reader endpoint-profile
            :documentation "The profile against which it receives values (VOX-D11).")
   (operations :initform nil :reader endpoint-operations
               :documentation "Its operation table. The list is replaced, never altered, so that
a reader needs no lock.")
   (failures :initform nil :reader endpoint-failures
             :documentation "Its latest failures, as plists of the word's identifier, the
operation, the code, and the condition, kept here and disclosed only as it chooses (VOX-D8).")
   (last-id :initform 0)
   (lock :initform (bt2:make-lock :name "Vox endpoint") :reader endpoint-lock)
   (worker-count :initarg :workers :initform 1 :reader endpoint-worker-count
                 :documentation "How many worker threads serve the words carriers bring it (VOX-D9).")
   (queue :initform (lparallel.queue:make-queue) :reader endpoint-queue
          :documentation "The queue its workers take chains of words from, shared by every carrier
it serves.")
   (workers :initform nil :accessor endpoint-workers
            :documentation "Its running worker threads, started when a carrier first brings it a
word.")
   (stopping :initform nil :accessor endpoint-stopping)
   (replies :initform (make-hash-table :test 'eq) :reader endpoint-replies
            :documentation "For each submitter, its words' identifiers and their outcomes, kept to
suppress duplicates where an operation promises it (VOX-D17).")
   (reply-lock :initform (bt2:make-lock :name "Vox replies") :reader endpoint-reply-lock)
   (reply-changed :initform (bt2:make-condition-variable :name "Vox reply changed")
                  :reader endpoint-reply-changed)
   (last-purge :initform 0 :accessor endpoint-last-purge))
  (:documentation "A party to Vox exchange, which submits words, serves them from its operation
table, or both (VOX-D6)."))

(defmethod print-object ((endpoint endpoint) stream)
  (print-unreadable-object (endpoint stream :type t)
    (format stream "~s" (endpoint-name endpoint))))

(defun make-endpoint (&key name (registry (make-registry)) (profile *datum-profile*) (workers 1))
  "Make an endpoint named NAME, a keyword, which resolves symbols through REGISTRY, receives
values within PROFILE, and serves with WORKERS threads. It serves :describe from the start
(VOX-D21)."
  (check-type name keyword)
  (check-type registry registry)
  (check-type profile profile)
  (check-type workers (integer 1))
  (make-instance 'endpoint :name name :registry registry :profile profile :workers workers))

(defun find-operation (endpoint name)
  "The operation ENDPOINT serves under NAME, or NIL."
  (find name (endpoint-operations endpoint) :key #'operation-name))

(defun %install-operation (endpoint operation)
  (bt2:with-lock-held ((endpoint-lock endpoint))
    (setf (slot-value endpoint 'operations)
          (cons operation (remove (operation-name operation) (endpoint-operations endpoint)
                                  :key #'operation-name))))
  (operation-name operation))

(defun install-operation (endpoint operation)
  "Install OPERATION in ENDPOINT's table, replacing any of its name. Return its name."
  (when (eq (operation-name operation) :describe)
    (error "Every endpoint serves :describe itself, and it may not be redefined (VOX-D21)."))
  (%install-operation endpoint operation))

(defun remove-operation (endpoint name)
  "Remove the operation named NAME from ENDPOINT's table. Return true if it was there."
  (when (eq name :describe)
    (error "Every endpoint serves :describe, and it may not be removed (VOX-D21)."))
  (bt2:with-lock-held ((endpoint-lock endpoint))
    (let ((operations (endpoint-operations endpoint)))
      (when (find name operations :key #'operation-name)
        (setf (slot-value endpoint 'operations)
              (remove name operations :key #'operation-name))
        t))))

(defmacro define-operation ((endpoint name &rest options
                             &key effect payload result authority suppress-duplicates
                                  documentation)
                            (payload-var) &body body)
  "Define the operation NAME in ENDPOINT's table, run by BODY with PAYLOAD-VAR bound to the word's
payload, and its call context readable with VOX-CONTEXT. The options are evaluated: EFFECT, one
of :safe, :idempotent, or :effecting, the default (VOX-D18); PAYLOAD and RESULT, the shapes they
must match (VOX-D21); AUTHORITY, the Datum token the operation requires (VOX-D20);
SUPPRESS-DUPLICATES, T or seconds (VOX-D17); and DOCUMENTATION. BODY's value is the result."
  (declare (ignore effect payload result authority suppress-duplicates documentation))
  `(install-operation ,endpoint
                      (make-operation ,name (lambda (,payload-var) ,@body) ,@options)))

(defun next-word-id (endpoint)
  "The identifier ENDPOINT gives the next word it submits: an integer, counting from 1 (VOX-D17)."
  (bt2:with-lock-held ((endpoint-lock endpoint))
    (incf (slot-value endpoint 'last-id))))

;;; :describe (VOX-D21)

(defparameter *describe-result-shape*
  '(:plist ((:endpoint :type :keyword :required t)
            (:operations
             :required t
             :type (:list (:plist ((:name :type :keyword :required t)
                                   (:effect :type (:member :safe :idempotent :effecting)
                                            :required t)
                                   (:authority :type :any)
                                   (:payload :type :any)
                                   (:result :type :any)
                                   (:suppress-duplicates :type :number)
                                   (:documentation :type :string)))))))
  "The shape of what :describe returns.")

(defun describe-operation (operation)
  "OPERATION's declarations, as Datum: its name and effect class, and whichever of its required
authority, shapes, retention, and documentation it declares."
  (append (list :name (operation-name operation) :effect (operation-effect operation))
          (loop for (key reader) in '((:authority operation-authority)
                                      (:payload operation-payload-shape)
                                      (:result operation-result-shape)
                                      (:suppress-duplicates operation-retention)
                                      (:documentation operation-documentation))
                for value = (funcall reader operation)
                when value collect key and collect value)))

(defun describe-endpoint (endpoint)
  "What ENDPOINT's :describe returns: its name, and its operations' declarations in order of name."
  (list :endpoint (endpoint-name endpoint)
        :operations (mapcar #'describe-operation
                            (sort (copy-list (endpoint-operations endpoint)) #'string<
                                  :key #'operation-name))))

(defmethod initialize-instance :after ((endpoint endpoint) &key)
  (%install-operation endpoint
                      (make-operation :describe
                                      (lambda (payload)
                                        (declare (ignore payload))
                                        (describe-endpoint endpoint))
                                      :effect :safe :payload :null
                                      :result *describe-result-shape*
                                      :documentation "Describe this endpoint's operations.")))

;;; Authorization (VOX-D20)

(defun authority-grants-p (presented required)
  "True if the PRESENTED authority grants the token REQUIRED: it is that token, or a list holding
it."
  (or (datum-equal presented required)
      (and (proper-list-p presented)
           (member required presented :test #'datum-equal)
           t)))

(defgeneric authorize (endpoint context operation)
  (:documentation "True if ENDPOINT may run OPERATION for the word whose call CONTEXT is given
(VOX-D20). It is called before the payload's shape is checked. The default authorizes an
operation that requires no authority, and one whose required token the word's authority grants:
the authority is that token, or a list holding it.")
  (:method ((endpoint endpoint) context operation)
    (let ((required (operation-authority operation)))
      (or (null required)
          (authority-grants-p (call-context-authority context) required)))))

;;; Cancellation (VOX-D7, VOX-D20)

(defgeneric authorize-cancellation (endpoint request context)
  (:documentation "True if ENDPOINT may withdraw, at the REQUEST given as a call context, the word
whose own call CONTEXT is given (VOX-D20). The default lets only the word's submitter cancel it.")
  (:method ((endpoint endpoint) request context)
    (eq (call-context-submitter request) (call-context-submitter context))))

;;; Failure detail (VOX-D8)

(defparameter *disclosed-message-length* 1024
  "The most characters of a condition's printed message an endpoint that discloses it discloses.")

(defgeneric disclose-failure (endpoint condition)
  (:documentation "True if ENDPOINT discloses, in a failure's detail, the class name and printed
message of the CONDITION that caused it (VOX-D8). The default discloses nothing more than the
public failure code.")
  (:method ((endpoint endpoint) condition)
    (declare (ignore condition))
    nil))

(defgeneric note-failure (endpoint word code condition)
  (:documentation "Keep CONDITION, which made WORD fail with CODE, as ENDPOINT's diagnostic detail
(VOX-D8). The default keeps the latest *FAILURES-KEPT* in ENDPOINT-FAILURES.")
  (:method ((endpoint endpoint) word code condition)
    (let ((entry (list :word (word-id word) :operation (word-operation word)
                       :code code :condition condition)))
      (bt2:with-lock-held ((endpoint-lock endpoint))
        (let ((failures (cons entry (endpoint-failures endpoint))))
          (setf (slot-value endpoint 'failures)
                (subseq failures 0 (min (length failures) *failures-kept*))))))))

(defun scalar-string (string)
  "STRING with each character that is not a Unicode scalar value replaced by U+FFFD."
  (map 'string (lambda (char) (if (scalar-value-p char) char (code-char #xFFFD))) string))

(defun condition-class-name (condition)
  "The name of CONDITION's class, written with its package's name."
  (or (ignore-errors
       (with-standard-io-syntax
         (let ((*package* (find-package '#:keyword)))
           (scalar-string (prin1-to-string (class-name (class-of condition)))))))
      "?"))

(defun bounded-report (condition)
  "CONDITION's printed message, within the printer's bounds and *DISCLOSED-MESSAGE-LENGTH*, or
its class name if printing it signals an error."
  (handler-case
      (let ((text (with-standard-io-syntax
                    (let ((*print-readably* nil) (*print-circle* t) (*print-pretty* t)
                          (*print-length* 16) (*print-level* 4) (*print-lines* 8))
                      (princ-to-string condition)))))
        (scalar-string (subseq text 0 (min (length text) *disclosed-message-length*))))
    (error () (condition-class-name condition))))

(defun failure-detail (endpoint word code &key condition public)
  "The Datum detail of WORD's failure or refusal with CODE: the code, the operation, and the
word's identifier, then the PUBLIC plist, then CONDITION's class name and message if ENDPOINT
discloses them (VOX-D8)."
  (assert (member code *failure-codes*))
  (append (list :code code :operation (word-operation word) :word (word-id word))
          public
          (when (and condition (ignore-errors (disclose-failure endpoint condition)))
            (list :condition (condition-class-name condition)
                  :message (bounded-report condition)))))

(defun outcome-detail (word &rest more)
  "The Datum detail of WORD's end with no failure code — cancelled, skipped, or of unknown
outcome: the operation and the word's identifier, then MORE."
  (list* :operation (word-operation word) :word (word-id word) more))

(defun datum-refusal (condition)
  "The public detail of a payload refused by the Datum check: the path, and the reason."
  (append (list :path (datum-error-path condition)
                :reason (typecase condition
                          (datum-cycle :cycle)
                          (datum-limit-exceeded :limit)
                          (datum-unresolved-symbol :unresolved-symbol)
                          (t :outside-profile)))
          (when (typep condition 'datum-limit-exceeded)
            (list :limit (datum-error-limit condition)))))

(defun shape-refusal (condition)
  "The public detail of a payload that does not match its shape: the path, the reason, and the
type expected."
  (append (list :path (shape-mismatch-path condition) :reason (shape-mismatch-reason condition))
          (when (shape-mismatch-expected condition)
            (list :expected (shape-mismatch-expected condition)))))

;;; Serving. These are what every carrier calls: RECEIVE-PAYLOAD when a word is submitted, and
;;; SERVE-WORD when it starts.

(defun receive-payload (endpoint word)
  "Copy WORD's payload as ENDPOINT receives it, under its registry and profile, letting symbols
that do not resolve arrive as descriptors only if the operation's shape allows them (VOX-D4,
VOX-D5). Return the copy and NIL, or NIL and the detail of the word's refusal: :unknown-operation,
or :invalid-payload with the path and reason."
  (let ((operation (find-operation endpoint (word-operation word))))
    (if (null operation)
        (values nil (failure-detail endpoint word :unknown-operation))
        (handler-case
            (values (copy-datum (word-payload word) (endpoint-registry endpoint)
                                :profile (endpoint-profile endpoint)
                                :unresolved (if (operation-payload-descriptors-p operation)
                                                :descriptor
                                                :refuse))
                    nil)
          (datum-error (condition)
            (values nil (failure-detail endpoint word :invalid-payload
                                        :public (datum-refusal condition))))))))

(defun serve-word (endpoint word payload context)
  "Serve WORD at ENDPOINT, with PAYLOAD as RECEIVE-PAYLOAD gave it and CONTEXT as its call context.
Refuse it if its operation is unknown, its deadline has passed, AUTHORIZE declines it, or its
payload does not match the operation's shape; otherwise run its handler with CONTEXT bound, and
copy and check the result as the submitter receives it. Return the status, the result, the
detail, and the operation's effect class. An error the handler signals becomes :failed with the
code :handler-error, as does a result outside Datum or its shape; any other condition the handler
signals passes through (VOX-D8, VOX-D9, VOX-D17, VOX-D20, VOX-D21)."
  (let ((operation (find-operation endpoint (word-operation word))))
    (unless operation
      (return-from serve-word
        (values :refused nil (failure-detail endpoint word :unknown-operation) nil)))
    (let ((effect (operation-effect operation)))
      (flet ((decline (code &rest keys)
               (values :refused nil (apply #'failure-detail endpoint word code keys) effect))
             (fail (condition)
               (note-failure endpoint word :handler-error condition)
               (values :failed nil
                       (failure-detail endpoint word :handler-error :condition condition)
                       effect)))
        (when (deadline-passed-p (call-context-deadline context))
          (return-from serve-word (decline :deadline-exceeded)))
        (unless (handler-case (authorize endpoint context operation)
                  (error (condition)
                    (note-failure endpoint word :internal condition)
                    (return-from serve-word (decline :internal :condition condition))))
          (return-from serve-word (decline :unauthorized)))
        (let ((shape (operation-payload-shape operation)))
          (when shape
            (handler-case (match-shape payload shape)
              (shape-mismatch (condition)
                (return-from serve-word
                  (decline :invalid-payload :public (shape-refusal condition)))))))
        (let* ((result (handler-case (let ((*call-context* context))
                                       (funcall (operation-handler operation) payload))
                         (error (condition) (return-from serve-word (fail condition)))))
               (submitter (call-context-submitter context))
               (copy (handler-case
                         (copy-datum result (endpoint-registry submitter)
                                     :profile (endpoint-profile submitter)
                                     :unresolved (if (operation-result-descriptors-p operation)
                                                     :descriptor
                                                     :refuse))
                       (datum-error (condition) (return-from serve-word (fail condition)))))
               (shape (operation-result-shape operation)))
          (when shape
            (handler-case (match-shape copy shape)
              (shape-mismatch (condition) (return-from serve-word (fail condition)))))
          (values :succeeded copy nil effect))))))

;;; Duplicate suppression (VOX-D17, VOX-DRAFT-foundation-log-D7). An endpoint records the outcome
;;; of each word whose operation suppresses duplicates, by its submitter and identifier, from
;;; when the word starts until the operation's retention has passed since it ended. A word
;;; refused when it starts did not run, and its record is removed.

(defstruct (reply (:constructor make-reply ()))
  "The outcome of a word served once, for its duplicates."
  (done nil)
  (status nil)
  (result nil)
  (detail nil)
  (effect nil)
  (expiry nil))

(defun purge-replies (endpoint)
  "Forget the replies whose retention has passed, at most once a second. Hold the reply lock."
  (let ((now (get-internal-real-time)))
    (when (>= (- now (endpoint-last-purge endpoint)) internal-time-units-per-second)
      (setf (endpoint-last-purge endpoint) now)
      (loop for table being the hash-values of (endpoint-replies endpoint)
              using (hash-key submitter)
            do (loop for id being the hash-keys of table using (hash-value reply)
                     when (and (reply-expiry reply) (>= now (reply-expiry reply)))
                       do (remhash id table))
               (when (zerop (hash-table-count table))
                 (remhash submitter (endpoint-replies endpoint)))))))

(defun find-reply (endpoint submitter id)
  "The reply recorded for SUBMITTER's word numbered ID, unless its retention has passed."
  (let* ((table (gethash submitter (endpoint-replies endpoint)))
         (reply (and table (gethash id table))))
    (cond ((null reply) nil)
          ((and (reply-expiry reply) (deadline-passed-p (reply-expiry reply)))
           (remhash id table)
           nil)
          (t reply))))

(defun store-reply (endpoint submitter id reply)
  (let ((table (or (gethash submitter (endpoint-replies endpoint))
                   (setf (gethash submitter (endpoint-replies endpoint))
                         (make-hash-table :test 'eql)))))
    (setf (gethash id table) reply)))

(defun forget-reply (endpoint submitter id)
  (let ((table (gethash submitter (endpoint-replies endpoint))))
    (when table (remhash id table))))

(defun record-reply (endpoint reply retention status result detail effect)
  "Record the outcome of the word REPLY stands for, kept RETENTION seconds, and wake its waiting
duplicates."
  (bt2:with-lock-held ((endpoint-reply-lock endpoint))
    (setf (reply-status reply) status
          (reply-result reply) result
          (reply-detail reply) detail
          (reply-effect reply) effect
          (reply-expiry reply) (deadline-after retention)
          (reply-done reply) t)
    (bt2:condition-broadcast (endpoint-reply-changed endpoint))))

(defun answer-from-reply (reply submitter)
  "The outcome REPLY records, its result and detail copied afresh for SUBMITTER."
  (flet ((fresh (value)
           (copy-datum value (endpoint-registry submitter) :profile (endpoint-profile submitter)
                                                           :unresolved :descriptor)))
    (values (reply-status reply) (fresh (reply-result reply)) (fresh (reply-detail reply))
            (reply-effect reply))))

(defun serve-word-once (endpoint word payload context)
  "Serve WORD as SERVE-WORD does, but where its operation suppresses duplicates, answer a word
whose submitter and identifier have been served already with the outcome recorded for it: at
once if that word has ended, and otherwise when it ends; or with :unknown if this word's deadline
passes first, since the original may by then have run (VOX-D17)."
  (let* ((operation (find-operation endpoint (word-operation word)))
         (retention (and operation (operation-retention operation))))
    (unless retention
      (return-from serve-word-once (serve-word endpoint word payload context)))
    (let ((submitter (call-context-submitter context))
          (id (word-id word))
          (deadline (call-context-deadline context))
          (lock (endpoint-reply-lock endpoint)))
      (loop
        (let ((reply nil) (mine nil))
          (bt2:with-lock-held (lock)
            (purge-replies endpoint)
            (setf reply (find-reply endpoint submitter id))
            (if (null reply)
                (setf reply (store-reply endpoint submitter id (make-reply))
                      mine t)
                (loop until (or (reply-done reply)
                                (not (eq reply (find-reply endpoint submitter id)))
                                (deadline-passed-p deadline))
                      do (if deadline
                             (bt2:condition-wait (endpoint-reply-changed endpoint) lock
                                                 :timeout (seconds-until deadline))
                             (bt2:condition-wait (endpoint-reply-changed endpoint) lock)))))
          (cond (mine
                 (return (serve-and-record endpoint word payload context reply retention)))
                ((reply-done reply)
                 (return (answer-from-reply reply submitter)))
                ((deadline-passed-p deadline)
                 (return (values :unknown nil (outcome-detail word)
                                 (operation-effect operation))))))))))

(defun serve-and-record (endpoint word payload context reply retention)
  "Serve WORD, and record its outcome in REPLY, or remove REPLY if the word was refused. If
serving ends abnormally, record the outcome as unknown."
  (let ((normal nil))
    (unwind-protect
         (multiple-value-bind (status result detail effect)
             (serve-word endpoint word payload context)
           (if (eq status :refused)
               (bt2:with-lock-held ((endpoint-reply-lock endpoint))
                 (forget-reply endpoint (call-context-submitter context) (word-id word))
                 (bt2:condition-broadcast (endpoint-reply-changed endpoint)))
               (record-reply endpoint reply retention status result detail effect))
           (setf normal t)
           (values status result detail effect))
      (unless normal
        (record-reply endpoint reply retention :unknown nil (outcome-detail word)
                      (let ((operation (find-operation endpoint (word-operation word))))
                        (and operation (operation-effect operation))))))))
