;;;; effects.lisp — A worked effects executor (VOX-D16)

;;; Effects queued as Vox words while a branch acts, submitted as one chain when it commits, and
;;; discarded, with the branch's state restored, if it fails (SEED-0009, "Effects as queued
;;; words" and "Transactions"). The chain is an ordered batch, not a transaction (VOX-D10):
;;; discarding the queue undoes the act phase only, before any effect runs, and once the chain is
;;; submitted nothing is undone. The commit's report says what was applied, and the application
;;; reconciles from it; how a commit recovers is VOX-O44. The second half of the file is the
;;; worked example: a branch of notes, the test double VOX-D16 names, and the services its
;;; effects reach.

(defpackage #:vox.effects
  (:use #:cl #:vox)
  (:documentation "A worked effects executor (VOX-D16): effects queued as Vox words during a
branch's act phase, submitted as a chain at commit, and discarded if the act fails.")
  (:export
   ;; Transactions and effects
   #:with-transaction #:queue-effect #:*transaction* #:transaction #:transaction-carrier
   ;; Commit reports
   #:commit-report #:report-effects #:report-applied #:report-ended-by #:report-skipped
   #:report-outstanding #:report-unsubmitted #:report-complete-p
   #:effect-outcome #:effect-word #:effect-completion #:effect-status #:effect-result
   #:effect-detail #:effect-retry-allowed-p
   ;; The worked example
   #:notes-services #:make-notes-services #:services-endpoint #:services-stored
   #:services-indexed #:services-notified #:services-failing
   #:notes-branch #:make-notes-branch #:branch-state #:branch-carrier #:post-note))

(in-package #:vox.effects)

;;; Transactions

(defvar *transaction* nil
  "The transaction whose act phase is running, or NIL.")

(defclass transaction ()
  ((carrier :initarg :carrier :reader transaction-carrier
            :documentation "The carrier through which its effects are submitted, as one chain.")
   (queue :initform '() :accessor transaction-queue
          :documentation "The words queued, the latest first."))
  (:documentation "An act phase's queue of effects, and the one carrier they are submitted to."))

(defun queue-effect (operation payload &key carrier deadline authority buffers)
  "Queue, in the current transaction, a word asking for OPERATION on PAYLOAD, to be submitted
when the transaction commits, and return it. PAYLOAD is checked and copied now, so that a value
outside Datum fails the act phase, and what the act phase does to its own data afterwards
changes nothing. CARRIER, if given, must be the transaction's: effects for another carrier are
refused, since spreading them over several endpoints needs a coordinator (VOX-O44)."
  (let ((transaction *transaction*))
    (unless transaction
      (error "An effect is queued only while a transaction's act phase runs."))
    (when (and carrier (not (eq carrier (transaction-carrier transaction))))
      (error "A transaction's effects go through its one carrier, ~a, not ~a (VOX-O44)."
             (transaction-carrier transaction) carrier))
    (let ((word (make-word operation
                           (copy-datum payload
                                       (endpoint-registry
                                        (carrier-client (transaction-carrier transaction)))
                                       :unresolved :descriptor)
                           :deadline deadline :authority authority :buffers buffers)))
      (push word (transaction-queue transaction))
      word)))

(defun commit (transaction)
  "Submit TRANSACTION's effects as one chain, await each within its deadline, and return the
commit's report. Nothing is undone, whatever the report says."
  (let ((words (reverse (transaction-queue transaction))))
    (make-commit-report
     :effects
     (if (null words)
         '()
         (let ((completions (vox-submit (transaction-carrier transaction) words)))
           (if (null completions)
               (mapcar (lambda (word) (make-effect-outcome :word word)) words)
               (mapcar (lambda (word completion)
                         (handler-case (vox-await completion)
                           (error () nil))
                         (make-effect-outcome :word word :completion completion))
                       words completions)))))))

(defmacro with-transaction ((carrier &optional (place nil placep)) &body body)
  "Run BODY, an act phase, with a fresh queue of effects for CARRIER. If BODY returns, submit the
queued effects as one chain, and return BODY's first value and the commit's report. If BODY
exits otherwise, as an error unwinding it does, discard the queue, so that no effect runs, and
restore PLACE, if given, to the copy of its tree taken on entry; PLACE's subforms are evaluated
more than once. Within another transaction's act phase, the transaction joins it: its effects
are queued in the enclosing transaction and committed with it, its report is NIL, and its
unwinding discards only its own effects."
  (let ((transaction (gensym "TRANSACTION"))
        (parent (gensym "PARENT"))
        (snapshot (gensym "SNAPSHOT"))
        (normal (gensym "NORMAL"))
        (value (gensym "VALUE")))
    `(let* ((,parent *transaction*)
            (,transaction (make-instance 'transaction :carrier ,carrier))
            ,@(when placep `((,snapshot (copy-tree ,place))))
            (,normal nil))
       (when (and ,parent (not (eq (transaction-carrier ,parent)
                                   (transaction-carrier ,transaction))))
         (error "A transaction within another goes through its carrier (VOX-O44)."))
       (let ((,value (unwind-protect
                          (multiple-value-prog1 (let ((*transaction* ,transaction)) ,@body)
                            (setf ,normal t))
                        (unless ,normal
                          (setf (transaction-queue ,transaction) '())
                          ,@(when placep `((setf ,place ,snapshot)))))))
         (if ,parent
             (progn (setf (transaction-queue ,parent)
                          (append (transaction-queue ,transaction)
                                  (transaction-queue ,parent)))
                    (values ,value nil))
             (values ,value (commit ,transaction)))))))

;;; Commit reports

(defstruct (effect-outcome (:conc-name effect-))
  "An effect of a commit: its word, and its completion, NIL if the chain was never submitted."
  (word nil :read-only t)
  (completion nil :read-only t))

(defun effect-status (outcome)
  "OUTCOME's status, read from its completion as it now stands: a terminal status; NIL while its
word is outstanding, its wait at commit having ended first; or :UNSUBMITTED if the chain was
never submitted."
  (let ((completion (effect-completion outcome)))
    (if completion (completion-status completion) :unsubmitted)))

(defun effect-result (outcome)
  "The result of OUTCOME's word, if it succeeded."
  (let ((completion (effect-completion outcome)))
    (and completion (completion-result completion))))

(defun effect-detail (outcome)
  "The detail of OUTCOME's word, if it did not succeed (VOX-D8)."
  (let ((completion (effect-completion outcome)))
    (and completion (completion-detail completion))))

(defun effect-retry-allowed-p (outcome)
  "True if OUTCOME's word, having ended, may be submitted again (VOX-D18), as RETRY-SUBMISSION is
offered: it did not run, or its effect class allows it."
  (let ((completion (effect-completion outcome)))
    (and completion (completion-status completion)
         (not (eq (completion-status completion) :succeeded))
         (retry-allowed-p completion))))

(defstruct commit-report
  "What a commit's chain did: an outcome for each effect, in the order queued."
  (effects '() :read-only t))

(defun report-effects (report)
  "The outcomes of REPORT's effects, in the order queued."
  (commit-report-effects report))

(defun report-with-status (report statuses)
  (remove-if-not (lambda (outcome) (member (effect-status outcome) statuses))
                 (report-effects report)))

(defun report-applied (report)
  "The outcomes of the effects that succeeded: those known to have been applied."
  (report-with-status report '(:succeeded)))

(defun report-ended-by (report)
  "The outcome of the effect that ended the chain — failed, refused, cancelled, or of unknown
outcome — or NIL if none did."
  (find-if (lambda (outcome)
             (member (effect-status outcome) '(:failed :refused :cancelled :unknown)))
           (report-effects report)))

(defun report-skipped (report)
  "The outcomes of the effects skipped after the one that ended the chain, which did not run."
  (report-with-status report '(:skipped)))

(defun report-outstanding (report)
  "The outcomes of the effects whose words had not ended when the commit stopped waiting."
  (report-with-status report '(nil)))

(defun report-unsubmitted (report)
  "The outcomes of the effects never submitted, the chain having been abandoned at admission."
  (report-with-status report '(:unsubmitted)))

(defun report-complete-p (report)
  "True if every effect of REPORT succeeded, as it now stands."
  (every (lambda (outcome) (eq (effect-status outcome) :succeeded)) (report-effects report)))

;;; The worked example: the services a branch of notes reaches through its effects. :store keeps
;;; a note and suppresses duplicates of its word, :index indexes it, idempotently, and :notify
;;; tells its subscribers, once for each time it runs. Any of them can be made to fail.

(defclass notes-services ()
  ((endpoint :initarg :endpoint :reader services-endpoint
             :documentation "The endpoint serving :store, :index, and :notify.")
   (stored :initform '() :accessor services-stored
           :documentation "The notes stored, the latest first.")
   (indexed :initform '() :accessor services-indexed
            :documentation "The identifiers of the notes indexed.")
   (notified :initform '() :accessor services-notified
             :documentation "The identifiers of the notes subscribers were told of, once for each
telling, the latest first.")
   (failing :initform '() :accessor services-failing
            :documentation "The operations that fail when they run, as a service that is down.")
   (lock :initform (bt2:make-lock :name "Vox notes services") :reader services-lock))
  (:documentation "The services of the worked example, with what each has done."))

(defun make-notes-services (&key (name :notes-services))
  "Make the services of the worked example, served by a new endpoint named NAME."
  (let* ((endpoint (make-endpoint :name name))
         (services (make-instance 'notes-services :endpoint endpoint)))
    (flet ((serve (operation payload record)
             (bt2:with-lock-held ((services-lock services))
               (when (member operation (services-failing services))
                 (error "The service ~(~a~) is down." operation))
               (funcall record payload))
             (getf payload :id)))
      (define-operation (endpoint :store
                         :suppress-duplicates t
                         :payload '(:plist ((:id :type :integer :required t)
                                            (:text :type :string :required t)))
                         :result :integer
                         :documentation "Store a note.")
          (payload)
        (serve :store payload (lambda (note) (push note (services-stored services)))))
      (define-operation (endpoint :index
                         :effect :idempotent
                         :payload '(:plist ((:id :type :integer :required t)
                                            (:text :type :string :required t)))
                         :result :integer
                         :documentation "Index a note.")
          (payload)
        (serve :index payload (lambda (note)
                                (pushnew (getf note :id) (services-indexed services)))))
      (define-operation (endpoint :notify
                         :payload '(:plist ((:id :type :integer :required t)))
                         :result :integer
                         :documentation "Tell a note's subscribers of it.")
          (payload)
        (serve :notify payload (lambda (note)
                                 (push (getf note :id) (services-notified services))))))
    services))

;;; The worked example: a branch of notes, the test double of a Seed branch (VOX-D16). Its state
;;; is a plist, as a branch's of-state is; posting a note changes it in an act phase that queues
;;; the note's effects, and reconciles from the commit's report, recording the effects not known
;;; to have been applied, rather than pretending to undo what was.

(defclass notes-branch ()
  ((state :initform (list :next-id 1 :notes '() :unapplied '()) :accessor branch-state
          :documentation "The branch's state: the next note's identifier, the notes posted, and,
for each note whose effects were not all applied, the operations not known to have been.")
   (carrier :initarg :carrier :reader branch-carrier
            :documentation "The carrier its effects are submitted through."))
  (:documentation "A branch of notes: the worked example's test double of a Seed branch."))

(defun make-notes-branch (carrier)
  "Make a branch of notes whose effects are submitted through CARRIER."
  (make-instance 'notes-branch :carrier carrier))

(defun post-note (branch text)
  "Post a note of TEXT to BRANCH: in an act phase, add it to the branch's state and queue its
effects — store it, index it, and notify its subscribers — then commit, and reconcile from the
report. Return the note's identifier and the report. An empty TEXT fails the act phase: the
state is restored and no effect runs."
  (multiple-value-bind (id report)
      (with-transaction ((branch-carrier branch) (branch-state branch))
        (let ((id (getf (branch-state branch) :next-id)))
          (setf (getf (branch-state branch) :next-id) (1+ id))
          (push (list :id id :text text) (getf (branch-state branch) :notes))
          (when (zerop (length text))
            (error "A note has text."))
          (queue-effect :store (list :id id :text text))
          (queue-effect :index (list :id id :text text))
          (queue-effect :notify (list :id id))
          id))
    (reconcile branch id report)
    (values id report)))

(defun reconcile (branch id report)
  "Record in BRANCH's state, for the note numbered ID, the operations of REPORT's effects not known
to have been applied: those that ended the chain, were skipped, are outstanding, or were never
submitted. What was applied stays applied (VOX-D10)."
  (unless (report-complete-p report)
    (push (list :id id
                :unapplied (mapcar (lambda (outcome) (word-operation (effect-word outcome)))
                                   (remove-if (lambda (outcome)
                                                (eq (effect-status outcome) :succeeded))
                                              (report-effects report))))
          (getf (branch-state branch) :unapplied))))
