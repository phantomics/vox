;;;; test/test-faults.lisp — Conformance: faults injected around the carrier under test (VOX-D17,
;;;; VOX-D18, VOX-DRAFT-foundation-log-D17, VOX-DRAFT-foundation-log-D18).
;;;;
;;;; Conformance tests, defined for every carrier of *CONFORMANCE-CARRIERS*, on worker threads:
;;;; each wraps the carrier under test in a fault carrier, which loses, delays, duplicates, and
;;;; reorders the words and completions a test asks it to, or ends the peer, so that every status
;;;; of VOX-D17 is reached through the carrier under test. Delays are gates the test opens, but
;;;; for one of a sixth of a second, which the fault carrier waits; the losses noticed only at a
;;;; deadline use deadlines and graces of a twentieth of a second.

(in-package #:vox-tests)
(in-conformance-topic faults)

(defun make-faulty-carrier (client server &key faults (grace 1))
  "The carrier under test from CLIENT to SERVER, wrapped in a fault carrier injecting FAULTS."
  (make-fault-carrier :inner (make-test-carrier :client client :server server)
                      :faults faults :grace grace))

(defun faults-for (operation &rest faults)
  "A function giving FAULTS for a word naming OPERATION, and none for any other."
  (lambda (word) (and (eq (word-operation word) operation) faults)))

(defun define-counted (endpoint name &rest options)
  "Define on ENDPOINT the operation NAME, with OPTIONS, returning its payload and counting its
calls. Return a function giving the count."
  (let ((calls 0)
        (lock (bt2:make-lock)))
    (install-operation endpoint (apply #'make-operation name
                                       (lambda (payload)
                                         (bt2:with-lock-held (lock) (incf calls))
                                         payload)
                                       options))
    (lambda () (bt2:with-lock-held (lock) calls))))

;;; Losses

(def-conformance-test a-word-lost-before-admission-signals-unavailable
  "A word the carrier cannot take signals VOX-UNAVAILABLE from VOX-SUBMIT and is never queued;
ABORT returns NIL, and WAIT-AGAIN tries the submission again."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((calls (define-counted server :note :effect :safe))
           (carrier (make-faulty-carrier client server
                                         :faults (faults-for :note :refuse-admission t))))
      (assert-that (handler-case (vox-submit carrier (make-word :note 1))
                     (vox-unavailable (condition) condition))
                   (instance-of 'vox-unavailable
                                (has-accessors 'vox-unavailable-carrier carrier)))
      (is (null (handler-bind ((vox-unavailable (lambda (c) (declare (ignore c))
                                                  (invoke-restart 'abort))))
                  (vox-submit carrier (make-word :note 2)))))
      (is (eql 3 (outcome (handler-bind ((vox-unavailable
                                           (lambda (c) (declare (ignore c))
                                             (setf (fault-carrier-faults carrier) nil)
                                             (invoke-restart 'wait-again))))
                            (vox-submit carrier (make-word :note 3))))))
      (is (= 1 (funcall calls))))))

(def-conformance-test a-word-dropped-in-transit-ends-unknown-without-running
  "A word the carrier detects lost in transit ends :unknown at once, and never runs; retrying it
is offered by its effect class."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((safe (define-counted server :peek :effect :safe))
          (effecting (define-counted server :post))
          (carrier (make-faulty-carrier client server
                                        :faults (lambda (word)
                                                  (declare (ignore word))
                                                  '(:drop-word t)))))
      (let ((done (vox-submit carrier (make-word :peek nil))))
        (is-true (vox-resolved-p done))
        (is (eq :unknown (completion-status done)))
        (assert-that (completion-detail done) (hasnt-plist-keys :code))
        (is (member 'retry-submission (restart-names-offered done))))
      (is-false (member 'retry-submission
                        (restart-names-offered (vox-submit carrier (make-word :post nil)))))
      (is (equal '(0 0) (list (funcall safe) (funcall effecting)))))))

(def-conformance-test a-word-lost-silently-ends-unknown-at-its-deadline
  "A word lost in transit without the carrier's knowing ends :unknown once its deadline and the
carrier's grace have passed, and never runs."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((calls (define-counted server :note :effect :safe))
           (carrier (make-faulty-carrier client server :grace 0.05
                                                       :faults (faults-for :note :lose-word t)))
           (done (vox-submit carrier (make-word :note 1 :deadline (deadline-after 0.05)))))
      (is-false (vox-resolved-p done))
      (is (eq :unknown (completion-ended done)))
      (is (= 0 (funcall calls))))))

(def-conformance-test a-completion-dropped-after-its-word-ran-ends-unknown
  "A completion lost after its word ran ends the word :unknown, though it took effect; retrying
an effecting word that suppresses no duplicates is not offered."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((calls (define-counted server :post))
           (carrier (make-faulty-carrier client server
                                         :faults (faults-for :post :drop-completion t)))
           (done (vox-submit carrier (make-word :post 1))))
      (is (eq :unknown (completion-ended done)))
      (is (= 1 (funcall calls)))
      (is-false (member 'retry-submission (restart-names-offered done))))))

(def-conformance-test a-retried-word-of-unknown-outcome-runs-once-where-duplicates-are-suppressed
  "When a completion is lost after an effecting word ran, and its operation suppresses
duplicates, RETRY-SUBMISSION is offered, and the retry receives the recorded outcome without
running the word again (VOX-D17, VOX-D18)."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((calls (define-counted server :post :suppress-duplicates t))
           (first t)
           (carrier (make-faulty-carrier client server
                                         :faults (lambda (word)
                                                   (declare (ignore word))
                                                   (when first
                                                     (setf first nil)
                                                     '(:drop-completion t)))))
           (retried nil))
      (is (equal "entry"
                 (handler-bind ((vox-remote-error
                                  (lambda (condition)
                                    (is (eq :unknown (vox-remote-error-status condition)))
                                    (setf retried t)
                                    (invoke-restart 'retry-submission))))
                   (vox-await (vox-submit carrier (make-word :post "entry")) :timeout 5))))
      (is-true retried)
      (is (= 1 (funcall calls))))))

(def-conformance-test a-completion-lost-silently-ends-unknown-at-its-deadline
  "A completion lost without the carrier's knowing ends its word :unknown once the deadline and
the carrier's grace have passed, though the word ran."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((calls (define-counted server :note :effect :safe))
           (carrier (make-faulty-carrier client server :grace 0.05
                                         :faults (faults-for :note :lose-completion t)))
           (done (vox-submit carrier (make-word :note 1 :deadline (deadline-after 0.05)))))
      (is (eq :unknown (completion-ended done)))
      (is (= 1 (funcall calls))))))

(def-conformance-test a-completion-arriving-after-the-deadline-and-grace-is-discarded
  "A completion delayed past its word's deadline and the carrier's grace is discarded, and the
word ends :unknown, though it succeeded."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-counted server :note :effect :safe)
    (let* ((carrier (make-faulty-carrier client server :grace 0.05
                                         :faults (faults-for :note :delay-completion 1/6)))
           (done (vox-submit carrier (make-word :note 1 :deadline (deadline-after 0.05)))))
      (is (eq :unknown (completion-ended done))))))

;;; Duplicates

(def-conformance-test a-duplicated-word-runs-twice-unless-its-operation-suppresses-duplicates
  "A word the carrier delivers twice runs twice if its operation suppresses no duplicates, and
once if it does; either way its submitter receives one completion."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((plain (define-counted server :plain))
           (guarded (define-counted server :guarded :suppress-duplicates t))
           (carrier (make-faulty-carrier client server
                                         :faults (lambda (word)
                                                   (and (member (word-operation word)
                                                                '(:plain :guarded))
                                                        '(:duplicate-word t))))))
      (define-operation (server :marker :effect :safe) (payload) payload)
      (is (eql 1 (outcome (vox-submit carrier (make-word :plain 1)))))
      (is (eql 2 (outcome (vox-submit carrier (make-word :guarded 2)))))
      ;; The duplicates were queued before the marker, and the endpoint's one worker serves in
      ;; order, so both have been served when the marker's completion arrives.
      (outcome (vox-submit carrier (make-word :marker nil)))
      (is (equal '(2 1) (list (funcall plain) (funcall guarded)))))))

(def-conformance-test a-duplicated-completion-is-delivered-once
  "A completion the carrier delivers twice resolves its word once, with its outcome."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-counted server :note :effect :safe)
    (let ((carrier (make-faulty-carrier client server
                                        :faults (faults-for :note :duplicate-completion t))))
      (multiple-value-bind (result status) (outcome (vox-submit carrier (make-word :note 1)))
        (is (eql 1 result))
        (is (eq :succeeded status))))))

;;; Delays and reordering

(def-conformance-test words-reordered-in-transit-each-complete-as-their-own
  "Words delivered in another order than submitted run in the order delivered, and each
completion carries its own word's result."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((gate (make-gate))
           (noted '())
           (carrier (make-faulty-carrier client server
                                         :faults (lambda (word)
                                                   (and (eql 1 (word-payload word))
                                                        (list :delay-word
                                                              (lambda () (pass-gate gate))))))))
      (define-operation (server :note) (payload) (push payload noted) payload)
      (let* ((first (vox-submit carrier (make-word :note 1)))
             (second (vox-submit carrier (make-word :note 2))))
        (is (eql 2 (outcome second)))
        (is-false (vox-resolved-p first))
        (open-gate gate)
        (is (eql 1 (outcome first)))
        (is (equal '(2 1) (reverse noted)))))))

(def-conformance-test completions-reordered-each-reach-their-own-word
  "Completions delivered in another order than their words ended each resolve their own word."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-counted server :note :effect :safe)
    (let* ((gate (make-gate))
           (carrier (make-faulty-carrier client server
                                         :faults (lambda (word)
                                                   (and (eql 1 (word-payload word))
                                                        (list :delay-completion
                                                              (lambda () (pass-gate gate)))))))
           (first (vox-submit carrier (make-word :note 1)))
           (second (vox-submit carrier (make-word :note 2))))
      (is (eql 2 (outcome second)))
      (is-false (vox-resolved-p first))
      (open-gate gate)
      (is (eql 1 (outcome first))))))

(def-conformance-test a-word-delayed-past-its-deadline-is-refused-without-running
  "A word delayed in transit past its deadline is refused with :deadline-exceeded when it
arrives, and does not run; the caller's wait ends at the deadline."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((calls (define-counted server :note :effect :safe))
           (gate (make-gate))
           (carrier (make-faulty-carrier client server
                                         :faults (faults-for :note :delay-word
                                                             (lambda () (pass-gate gate)))))
           (done (vox-submit carrier (make-word :note 1 :deadline (deadline-after 0.05)))))
      (signals vox-timeout (vox-await done))
      (open-gate gate)
      (is (eq :refused (completion-ended done)))
      (assert-that (completion-detail done) (has-plist-entries :code :deadline-exceeded))
      (is (= 0 (funcall calls))))))

(def-conformance-test a-delayed-completion-is-received-by-waiting-again
  "A completion delayed past the caller's timeout, but within the deadline, is received by
waiting again."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-counted server :note :effect :safe)
    (let* ((gate (make-gate))
           (carrier (make-faulty-carrier client server
                                         :faults (faults-for :note :delay-completion
                                                             (lambda () (pass-gate gate))))))
      (is (eql 1 (handler-bind ((vox-timeout (lambda (c) (declare (ignore c))
                                               (open-gate gate)
                                               (invoke-restart 'wait-again))))
                   (vox-await (vox-submit carrier (make-word :note 1)) :timeout 0.05)))))))

;;; Chains, cancellation, and the peer's end

(def-conformance-test a-chain-whose-middle-completion-is-lost-reports-what-ran
  "In a chain whose second completion is lost, the second word ends :unknown, and the words
before and after it report that they ran: the submitter learns what was applied."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((calls (define-counted server :post))
           (carrier (make-faulty-carrier client server
                                         :faults (lambda (word)
                                                   (and (eql 2 (word-payload word))
                                                        '(:drop-completion t)))))
           (completions (vox-submit carrier (list (make-word :post 1) (make-word :post 2)
                                                  (make-word :post 3)))))
      (is (equal '(:succeeded :unknown :succeeded) (mapcar #'completion-ended completions)))
      (is (= 3 (funcall calls))))))

(def-conformance-test a-word-held-in-transit-is-withdrawn-by-cancelling
  "A word the carrier has not yet delivered is withdrawn by VOX-CANCEL: it ends :cancelled and
never runs."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((calls (define-counted server :note :effect :safe))
           (gate (make-gate))
           (carrier (make-faulty-carrier client server
                                         :faults (faults-for :note :delay-word
                                                             (lambda () (pass-gate gate)))))
           (done (vox-submit carrier (make-word :note 1))))
      (is-true (vox-cancel done))
      (is (eq :cancelled (completion-status done)))
      (open-gate gate)
      (outcome (vox-submit (make-test-carrier :client client :server server)
                           (make-word :note 2)))
      (is (= 1 (funcall calls))))))

(def-conformance-test when-the-peer-ends-undelivered-words-are-cancelled-and-delivered-unknown
  "When the serving peer ends, a word delivered and running ends :unknown, since it may take
effect; a word not yet delivered ends :cancelled, since it cannot have run; and later
submissions signal VOX-UNAVAILABLE."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((gate (make-gate))
           (started (make-gate))
           (held (make-gate))
           (carrier (make-faulty-carrier client server
                                         :faults (lambda (word)
                                                   (and (eql 2 (word-payload word))
                                                        (list :delay-word
                                                              (lambda () (pass-gate held))))))))
      (define-operation (server :work) (payload)
        (open-gate started)
        (pass-gate gate)
        payload)
      (let* ((running (vox-submit carrier (make-word :work 1)))
             (undelivered (progn (pass-gate started) (vox-submit carrier (make-word :work 2)))))
        (end-peer carrier)
        (is (equal '(:unknown :cancelled)
                   (list (completion-status running) (completion-status undelivered))))
        (signals vox-unavailable (vox-submit carrier (make-word :work 3)))
        (open-gate held)
        (open-gate gate)))))
