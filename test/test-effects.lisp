;;;; test/test-effects.lisp — The worked effects executor (VOX-D16, VOX-D10, VOX-D17, VOX-D18,
;;;; VOX-DRAFT-foundation-log-D19).
;;;;
;;;; Threaded tests: effects are served by the notes services' worker. Each test makes its own
;;;; services, branch, and carrier, and stops the services' endpoint when it ends; faults are
;;;; injected by a fault carrier wrapping the in-image carrier, and delays are gates the test
;;;; opens.

(in-package #:vox-tests)
(in-suite effects)

(defun call-with-notes (function &key faults (grace 1))
  "Call FUNCTION with fresh notes services, a branch of notes, and the carrier between them — an
in-image carrier, wrapped in a fault carrier injecting FAULTS if given — and stop the services'
endpoint when it returns or unwinds."
  (let* ((services (make-notes-services))
         (inner (make-in-image-carrier :client (make-test-endpoint :name :notes)
                                       :server (services-endpoint services)))
         (carrier (if faults
                      (make-fault-carrier :inner inner :faults faults :grace grace)
                      inner)))
    (unwind-protect (funcall function services (make-notes-branch carrier) carrier)
      (stop-endpoint (services-endpoint services)))))

(defmacro with-notes ((services branch carrier &rest options) &body body)
  "Run BODY with SERVICES, BRANCH, and CARRIER bound as CALL-WITH-NOTES makes them, with its
OPTIONS."
  `(call-with-notes (lambda (,services ,branch ,carrier)
                      (declare (ignorable ,services ,branch ,carrier))
                      ,@body)
                    ,@options))

(defun statuses (report)
  "The status of each of REPORT's effects, in order."
  (mapcar #'effect-status (report-effects report)))

(defun operations-of (outcomes)
  "The operations of the words of OUTCOMES."
  (mapcar (lambda (outcome) (word-operation (effect-word outcome))) outcomes))

;;; Acting and committing

(def-test effects-run-only-when-the-act-phase-commits ()
  "An effect queued during the act phase does not run until the act phase has returned; then the
effects run as one chain, and the report says each was applied."
  (with-notes (services branch carrier)
    (multiple-value-bind (value report)
        (with-transaction (carrier)
          (queue-effect :store '(:id 1 :text "one"))
          (queue-effect :notify '(:id 1))
          (is (null (services-stored services)))
          :acted)
      (is (eq :acted value))
      (is (equal '(:succeeded :succeeded) (statuses report)))
      (is-true (report-complete-p report))
      (is (equal '((:id 1 :text "one")) (services-stored services)))
      (is (equal '(1) (services-notified services))))))

(def-test posting-a-note-commits-its-effects-and-reports-them-applied ()
  "Posting a note adds it to the branch's state and stores, indexes, and notifies it; the report
says every effect was applied, and the branch records nothing unapplied."
  (with-notes (services branch carrier)
    (multiple-value-bind (id report) (post-note branch "first")
      (is (= 1 id))
      (is (equal '(:store :index :notify) (operations-of (report-applied report))))
      (is (null (report-ended-by report)))
      (is (null (report-skipped report)))
      (assert-that (branch-state branch)
                   (has-plist-entries :next-id 2 :notes '((:id 1 :text "first"))
                                      :unapplied '()))
      (is (equal '((:id 1 :text "first")) (services-stored services))))))

(def-test a-failed-act-phase-restores-the-state-and-runs-no-effect ()
  "An act phase that signals an error after changing the branch's state and queueing effects
leaves the state as it was and runs none of them."
  (with-notes (services branch carrier)
    (post-note branch "first")
    (let ((before (copy-tree (branch-state branch))))
      (signals error (post-note branch ""))
      (is (equal before (branch-state branch)))
      (is (= 1 (length (services-stored services)))))))

(def-test effects-are-queued-only-while-acting ()
  "An effect queued outside an act phase is refused."
  (signals error (queue-effect :store '(:id 1 :text "one"))))

(def-test an-effect-for-another-carrier-fails-the-act-phase ()
  "An effect for a carrier other than the transaction's is refused while acting, so the act
phase fails, its state is restored, and no effect runs (VOX-O44)."
  (with-notes (services branch carrier)
    (with-test-endpoints ((elsewhere :name :elsewhere))
      (let ((other (make-in-image-carrier :client elsewhere :server (services-endpoint services)))
            (state (list :count 0)))
        (signals error (with-transaction (carrier (getf state :count))
                         (setf (getf state :count) 1)
                         (queue-effect :notify '(:id 1))
                         (queue-effect :notify '(:id 2) :carrier other)))
        (is (= 0 (getf state :count)))
        (is (null (services-notified services)))))))

(def-test a-payload-outside-datum-fails-the-act-phase ()
  "An effect whose payload is not Datum is refused while acting, so the act phase fails and no
effect runs."
  (with-notes (services branch carrier)
    (signals datum-error (with-transaction (carrier)
                           (queue-effect :notify '(:id 1))
                           (queue-effect :store (list :id 2 :text #'car))))
    (is (null (services-notified services)))))

(def-test a-payload-is-copied-when-its-effect-is-queued ()
  "What the act phase does to a payload after queueing its effect does not change the effect."
  (with-notes (services branch carrier)
    (with-transaction (carrier)
      (let ((payload (list :id 1 :text (copy-seq "one"))))
        (queue-effect :store payload)
        (setf (getf payload :id) 99
              (char (getf payload :text) 0) #\x)))
    (is (equal '((:id 1 :text "one")) (services-stored services)))))

(def-test an-empty-transaction-commits-nothing ()
  "A transaction that queues no effect submits nothing, and its report is complete."
  (with-notes (services branch carrier)
    (multiple-value-bind (value report) (with-transaction (carrier) :nothing)
      (is (eq :nothing value))
      (is (null (report-effects report)))
      (is-true (report-complete-p report)))))

(def-test a-transaction-within-another-joins-it ()
  "A transaction within another's act phase queues its effects in the enclosing transaction,
which commits them with its own, in the order queued; its report is NIL, and if it fails, only
its own effects are discarded."
  (with-notes (services branch carrier)
    (multiple-value-bind (value report)
        (with-transaction (carrier)
          (queue-effect :store '(:id 1 :text "one"))
          (multiple-value-bind (inner-value inner-report)
              (with-transaction (carrier)
                (queue-effect :index '(:id 1 :text "one"))
                :inner)
            (is (equal '(:inner nil) (list inner-value inner-report))))
          (handler-case (with-transaction (carrier)
                          (queue-effect :notify '(:id 1))
                          (error "The inner act fails."))
            (error () nil))
          :outer)
      (is (eq :outer value))
      (is (equal '(:store :index) (operations-of (report-applied report))))
      (is (null (services-notified services))))))

;;; The chain that fails partway (VOX-D16)

(def-test a-chain-failing-at-its-third-effect-leaves-the-first-two-applied ()
  "When the third effect fails after the first two have taken effect, the report says the first
two were applied and the third ended the chain; nothing is undone, the branch keeps the note and
records the effect not applied, and no retry is offered for the effecting word that failed
(VOX-D10, VOX-D18)."
  (with-notes (services branch carrier)
    (push :notify (services-failing services))
    (multiple-value-bind (id report) (post-note branch "first")
      (is (equal '(:succeeded :succeeded :failed) (statuses report)))
      (is (equal '(:store :index) (operations-of (report-applied report))))
      (let ((ended-by (report-ended-by report)))
        (is (eq :notify (word-operation (effect-word ended-by))))
        (assert-that (effect-detail ended-by) (has-plist-entries :code :handler-error))
        (is-false (effect-retry-allowed-p ended-by))
        (is-false (member 'retry-submission
                          (restart-names-offered (effect-completion ended-by)))))
      (is (equal (list (list :id id :text "first")) (services-stored services)))
      (is (equal (list id) (services-indexed services)))
      (is (null (services-notified services)))
      (assert-that (branch-state branch)
                   (has-plist-entries :notes (list (list :id id :text "first"))
                                      :unapplied (list (list :id id :unapplied '(:notify))))))))

(def-test a-failed-idempotent-effect-skips-the-rest-and-may-be-retried ()
  "When an idempotent effect fails, the effects after it are skipped, not run; a retry is offered
for it, and once its service is up again, retrying it applies it; the skipped effect stays
unapplied, for the application to reconcile."
  (with-notes (services branch carrier)
    (push :index (services-failing services))
    (multiple-value-bind (id report) (post-note branch "first")
      (is (equal '(:succeeded :failed :skipped) (statuses report)))
      (is (equal '(:notify) (operations-of (report-skipped report))))
      (let ((ended-by (report-ended-by report)))
        (is-true (effect-retry-allowed-p ended-by))
        (setf (services-failing services) '())
        (is (eql id (handler-bind ((vox-remote-error
                                     (lambda (c) (declare (ignore c))
                                       (invoke-restart 'retry-submission))))
                      (vox-await (effect-completion ended-by))))))
      (is (equal (list id) (services-indexed services)))
      (is (null (services-notified services)))
      (assert-that (branch-state branch)
                   (has-plist-entries :unapplied (list (list :id id
                                                             :unapplied '(:index :notify))))))))

(def-test an-effect-of-unknown-outcome-is-reported-and-retried-once ()
  "When the completion of the store is lost after it ran, the report says its outcome is unknown
while the effects after it ran; a retry is offered, since the store suppresses duplicates, and
the retry receives the recorded outcome without storing the note twice (VOX-D17, VOX-D18)."
  (let ((first t))
    (with-notes (services branch carrier
                 :faults (lambda (word)
                           (when (and first (eq (word-operation word) :store))
                             (setf first nil)
                             '(:drop-completion t))))
      (multiple-value-bind (id report) (post-note branch "first")
        (is (equal '(:unknown :succeeded :succeeded) (statuses report)))
        (let ((ended-by (report-ended-by report)))
          (is (eq :store (word-operation (effect-word ended-by))))
          (is-true (effect-retry-allowed-p ended-by))
          (is (eql id (handler-bind ((vox-remote-error
                                       (lambda (c) (declare (ignore c))
                                         (invoke-restart 'retry-submission))))
                        (vox-await (effect-completion ended-by))))))
        (is (= 1 (length (services-stored services))))))))

(def-test an-effect-whose-wait-ends-is-reported-outstanding ()
  "An effect whose completion has not arrived by its deadline is reported outstanding when the
commit stops waiting for it; the report reads its completion as it stands, and says how it ended
once it arrives."
  (let ((gate (make-gate)))
    (with-notes (services branch carrier
                 :faults (lambda (word)
                           (and (eq (word-operation word) :notify)
                                (list :delay-completion (lambda () (pass-gate gate))))))
      (multiple-value-bind (value report)
          (with-transaction (carrier)
            (queue-effect :store '(:id 1 :text "one"))
            (queue-effect :notify '(:id 1) :deadline (deadline-after 0.05)))
        (declare (ignore value))
        (is (equal '(:succeeded nil) (statuses report)))
        (is (equal '(:notify) (operations-of (report-outstanding report))))
        (is-false (report-complete-p report))
        (open-gate gate)
        (is (eq :succeeded (completion-ended (effect-completion (second (report-effects
                                                                         report))))))
        (is-true (report-complete-p report))))))

(def-test an-abandoned-submission-leaves-every-effect-unsubmitted ()
  "When the carrier cannot take the commit's chain and the submission is abandoned, every effect
is reported unsubmitted, none runs, and the branch records them all unapplied; the act phase's
state stands."
  (with-notes (services branch carrier
               :faults (lambda (word)
                         (and (eq (word-operation word) :store) '(:refuse-admission t))))
    (multiple-value-bind (id report)
        (handler-bind ((vox-unavailable (lambda (c) (declare (ignore c))
                                          (invoke-restart 'abort))))
          (post-note branch "first"))
      (is (equal '(:unsubmitted :unsubmitted :unsubmitted) (statuses report)))
      (is (= 3 (length (report-unsubmitted report))))
      (is (null (services-stored services)))
      (assert-that (branch-state branch)
                   (has-plist-entries :notes (list (list :id id :text "first"))
                                      :unapplied (list (list :id id :unapplied
                                                             '(:store :index :notify))))))))
