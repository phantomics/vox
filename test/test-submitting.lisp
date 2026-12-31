;;;; test/test-submitting.lisp — Conformance: submitting and awaiting words (VOX-D7, VOX-D8,
;;;; VOX-D18, VOX-D19, VOX-DRAFT-foundation-log-D13).
;;;;
;;;; Conformance tests, defined for every carrier of *CONFORMANCE-CARRIERS*, on worker threads. Each test stops its
;;;; endpoints when it ends; a handler held at a gate waits no more than seconds, and the
;;;; timeouts tested are of a twentieth of a second.

(in-package #:vox-tests)
(in-conformance-topic submitting)

(defmacro define-test-quote (endpoint)
  "Define on ENDPOINT the operation :quote of the Plan's sketch."
  `(define-operation (,endpoint :quote :effect :safe
                                       :payload '(:plist ((:symbol :type :string :required t)))
                                       :result '(:plist ((:symbol :type :string)
                                                         (:bid :type :rational))))
       (payload)
     (list :symbol (getf payload :symbol) :bid 101/4)))

(def-conformance-test the-plans-sketch-runs-on-a-worker
  "The Plan's sketch: a word submitted through an in-image carrier is served by the serving
endpoint's worker, and its result awaited."
  (with-test-endpoints ((prices :name :prices) (desk :name :desk))
    (define-test-quote prices)
    (let* ((carrier (make-test-carrier :client desk :server prices))
           (done (vox-submit carrier (make-word :quote '(:symbol "ACME")) :timeout 1)))
      (assert-that done (instance-of 'completion (has-accessors 'completion-carrier carrier)))
      (is (equal '(:symbol "ACME" :bid 101/4) (vox-await done :timeout 1)))
      (is-true (vox-resolved-p done))
      (is (eq :safe (completion-effect done))))))

(def-conformance-test a-handler-runs-on-another-thread
  "A word is served on a thread of the serving side, not on the thread that submits it."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((submitter (bt2:current-thread))
          (elsewhere nil))
      (define-operation (server :where) (payload)
        (declare (ignore payload))
        (setf elsewhere (not (eq submitter (bt2:current-thread))))
        nil)
      (let ((carrier (make-test-carrier :client client :server server)))
        (vox-await (vox-submit carrier (make-word :where nil)))
        (is-true elsewhere)))))

(def-conformance-test submitting-numbers-words-and-gives-them-the-default-deadline
  "A submitted word is numbered by its submitter, and a word with no deadline is given one
*DEFAULT-DEADLINE* seconds ahead, which its completion records."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :echo) (payload) payload)
    (let* ((carrier (make-test-carrier :client client :server server))
           (*default-deadline* 30)
           (word (make-word :echo nil))
           (done (vox-submit carrier word)))
      (is (= 1 (word-id word)))
      (is (< 29 (seconds-until (completion-deadline done)) 31))
      (vox-await done))))

(def-conformance-test a-word-that-does-not-succeed-signals-a-remote-error
  "Awaiting a word that was refused signals VOX-REMOTE-ERROR on the caller's side, carrying the
status and the detail."
  (with-test-endpoints ((prices :name :prices) (desk :name :desk))
    (define-test-quote prices)
    (let* ((carrier (make-test-carrier :client desk :server prices))
           (done (vox-submit carrier (make-word :quote '(:symbl "ACME")))))
      (handler-case (progn (vox-await done) (is-true nil "No error was signalled."))
        (vox-remote-error (condition)
          (assert-that condition
                       (has-accessors 'vox-remote-error-status :refused
                                      'vox-remote-error-completion done))
          (assert-that (vox-remote-error-detail condition)
                       (has-plist-entries :code :invalid-payload :path '(:symbl))))))))

(defun restart-names-offered (completion)
  "The names of the restarts offered when awaiting COMPLETION signals its remote error."
  (handler-case
      (handler-bind ((vox-remote-error
                       (lambda (condition)
                         (return-from restart-names-offered
                           (mapcar #'restart-name (compute-restarts condition))))))
        (vox-await completion))
    (error () :no-remote-error)))

(def-conformance-test retry-is-offered-only-where-it-is-safe
  "RETRY-SUBMISSION is offered for a refused word, which did not run, and for a failed safe or
idempotent word; not for a failed effecting word that suppresses no duplicates (VOX-D18).
USE-VALUE and ABORT are always offered."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (dolist (effect '(:safe :idempotent :effecting))
      (eval `(define-operation (,server ,effect :effect ,effect) (payload)
               (declare (ignore payload))
               (error "It failed."))))
    (let ((carrier (make-test-carrier :client client :server server)))
      (flet ((offered (operation payload)
               (restart-names-offered (vox-submit carrier (make-word operation payload)))))
        (is (member 'retry-submission (offered :safe nil)))
        (is (member 'retry-submission (offered :idempotent nil)))
        (is-false (member 'retry-submission (offered :effecting nil)))
        (is (member 'retry-submission (offered :nothing nil)))
        (is (subsetp '(use-value abort) (offered :effecting nil)))))))

(def-conformance-test retry-submission-submits-the-word-again-under-its-identifier
  "Invoking RETRY-SUBMISSION submits the word again, under its own identifier, and returns the
result of the new submission."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((calls 0))
      (define-operation (server :flaky :effect :idempotent) (payload)
        (declare (ignore payload))
        (if (= 1 (incf calls)) (error "Not yet.") :done))
      (let* ((carrier (make-test-carrier :client client :server server))
             (word (make-word :flaky nil))
             (result (handler-bind ((vox-remote-error
                                      (lambda (condition)
                                        (declare (ignore condition))
                                        (invoke-restart 'retry-submission))))
                       (vox-await (vox-submit carrier word)))))
        (is (eq :done result))
        (is (= 2 calls))
        (is (= 1 (word-id word)))))))

(def-conformance-test use-value-and-abort-answer-a-remote-error
  "USE-VALUE returns the value given in place of the result, and ABORT returns NIL."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :broken) (payload) (declare (ignore payload)) (error "Broken."))
    (let ((carrier (make-test-carrier :client client :server server)))
      (is (eq :instead (handler-bind ((vox-remote-error
                                        (lambda (c) (declare (ignore c))
                                          (invoke-restart 'use-value :instead))))
                         (vox-await (vox-submit carrier (make-word :broken nil))))))
      (is (null (handler-bind ((vox-remote-error
                                 (lambda (c) (declare (ignore c)) (invoke-restart 'abort))))
                  (vox-await (vox-submit carrier (make-word :broken nil)))))))))

(def-conformance-test awaiting-times-out-with-wait-again-and-abort
  "A wait that ends before the word does signals VOX-TIMEOUT; WAIT-AGAIN waits again, and ABORT
abandons the completion, returning NIL without withdrawing the word, which still ends."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((gate (make-gate)))
      (define-operation (server :held) (payload)
        (declare (ignore payload))
        (pass-gate gate)
        :released)
      (let* ((carrier (make-test-carrier :client client :server server))
             (done (vox-submit carrier (make-word :held nil)))
             (timeouts 0))
        (is (eq :released
                (handler-bind ((vox-timeout
                                 (lambda (condition)
                                   (incf timeouts)
                                   (is (eq done (vox-timeout-completion condition)))
                                   (open-gate gate)
                                   (invoke-restart 'wait-again))))
                  (vox-await done :timeout 0.05))))
        (is (= 1 timeouts))
        (let ((abandoned (vox-submit carrier (make-word :held nil))))
          (is (null (handler-bind ((vox-timeout
                                     (lambda (c) (declare (ignore c)) (invoke-restart 'abort))))
                      (vox-await abandoned :timeout 0.05))))
          (open-gate gate)
          (is (eq :succeeded (completion-ended abandoned))))))))

(def-conformance-test a-wait-ends-at-the-words-deadline
  "With no timeout, a wait ends at the word's deadline, whether or not the word has ended
(VOX-D19)."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((gate (make-gate)))
      (define-operation (server :held) (payload)
        (declare (ignore payload))
        (pass-gate gate))
      (let* ((carrier (make-test-carrier :client client :server server))
             (done (vox-submit carrier (make-word :held nil :deadline (deadline-after 0.05)))))
        (signals vox-timeout (vox-await done))
        (open-gate gate)
        (completion-ended done)))))

(def-conformance-test a-word-past-its-deadline-when-it-starts-is-refused
  "A word whose deadline passes while it waits behind another is refused with
:deadline-exceeded when its turn comes, and its handler does not run."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((gate (make-gate))
          (ran nil))
      (define-operation (server :held) (payload) (declare (ignore payload)) (pass-gate gate))
      (define-operation (server :late) (payload) (declare (ignore payload)) (setf ran t))
      (let* ((carrier (make-test-carrier :client client :server server))
             (first (vox-submit carrier (make-word :held nil)))
             (late (vox-submit carrier (make-word :late nil :deadline (deadline-after 0.05)))))
        (signals vox-timeout (vox-await late))
        (open-gate gate)
        (completion-ended first)
        (is (eq :refused (completion-ended late)))
        (assert-that (completion-detail late) (has-plist-entries :code :deadline-exceeded))
        (is-false ran)))))

(def-conformance-test a-handlers-error-arrives-as-data-not-as-the-condition
  "An error a handler signals reaches the caller as a :failed completion with public detail, the
condition kept by the serving endpoint (VOX-D8)."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :broken) (payload) (declare (ignore payload)) (error "Secret."))
    (let* ((carrier (make-test-carrier :client client :server server))
           (done (vox-submit carrier (make-word :broken nil))))
      (is (eq :failed (completion-ended done)))
      (is (equal (list :code :handler-error :operation :broken :word 1) (completion-detail done)))
      (is (= 1 (length (endpoint-failures server)))))))
