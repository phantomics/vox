;;;; test/test-workers.lisp — Conformance: a worker lost in a handler (VOX-D9, VOX-D17,
;;;; VOX-DRAFT-foundation-log-D11).
;;;;
;;;; Conformance tests, defined for every carrier of *CONFORMANCE-CARRIERS*, on worker threads. A
;;;; lost worker is made by a handler that signals a storage condition or leaves through its
;;;; thread's own abort restart; its replacement is shown by its serving the next word.

(in-package #:vox-tests)
(in-conformance-topic workers)

(define-condition test-worker-exhausted (storage-condition) ()
  (:documentation "A storage condition a handler signals, as exhausted storage would be."))

(def-conformance-test a-lost-worker-ends-its-word-unknown-and-is-replaced
  "A condition that is not an error ends the worker: the word it was serving ends :unknown, since
it may have partly run, the words chained after it are skipped, the cause is noted as a failure,
and a replacement worker serves the next word."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :exhaust) (payload)
      (declare (ignore payload))
      (error 'test-worker-exhausted))
    (define-operation (server :echo) (payload) payload)
    (let* ((carrier (make-test-carrier :client client :server server))
           (completions (vox-submit carrier (list (make-word :echo 1) (make-word :exhaust nil)
                                                  (make-word :echo 3)))))
      (is (equal '(:succeeded :unknown :skipped) (mapcar #'completion-ended completions)))
      (assert-that (completion-detail (second completions)) (hasnt-plist-keys :code))
      (assert-that (first (endpoint-failures server))
                   (has-plist-entries :operation :exhaust :code :internal))
      (is (eql 4 (outcome (vox-submit carrier (make-word :echo 4))))))))

(def-conformance-test a-handler-leaving-its-thread-ends-its-word-unknown
  "A non-local exit that leaves the handler — here through its thread's own abort restart — ends
the worker, and the word ends :unknown; a replacement serves the next word."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :leave) (payload)
      (declare (ignore payload))
      (invoke-restart (car (last (compute-restarts)))))
    (define-operation (server :echo) (payload) payload)
    (let ((carrier (make-test-carrier :client client :server server)))
      (is (eq :unknown (completion-ended (vox-submit carrier (make-word :leave nil)))))
      (is (eql 2 (outcome (vox-submit carrier (make-word :echo 2))))))))
