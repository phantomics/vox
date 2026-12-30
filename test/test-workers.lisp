;;;; test/test-workers.lisp — An endpoint's workers, their supervisor, stopping, and immediate
;;;; mode (VOX-D9, VOX-DRAFT-foundation-log-D11).
;;;;
;;;; Threaded tests, but for the last, which runs a carrier in immediate mode. A lost worker is
;;;; made by a handler that signals a storage condition or leaves through its thread's own abort
;;;; restart; its replacement is shown by its serving the next word.

(in-package #:vox-tests)
(in-suite workers)

(define-condition test-worker-exhausted (storage-condition) ()
  (:documentation "A storage condition a handler signals, as exhausted storage would be."))

(def-test a-lost-worker-ends-its-word-unknown-and-is-replaced ()
  "A condition that is not an error ends the worker: the word it was serving ends :unknown, since
it may have partly run, the words chained after it are skipped, the cause is noted as a failure,
and a replacement worker serves the next word."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :exhaust) (payload)
      (declare (ignore payload))
      (error 'test-worker-exhausted))
    (define-operation (server :echo) (payload) payload)
    (let* ((carrier (make-in-image-carrier :client client :server server))
           (completions (vox-submit carrier (list (make-word :echo 1) (make-word :exhaust nil)
                                                  (make-word :echo 3)))))
      (is (equal '(:succeeded :unknown :skipped) (mapcar #'completion-ended completions)))
      (assert-that (completion-detail (second completions)) (hasnt-plist-keys :code))
      (assert-that (first (endpoint-failures server))
                   (has-plist-entries :operation :exhaust :code :internal))
      (is (eql 4 (outcome (vox-submit carrier (make-word :echo 4))))))))

(def-test a-handler-leaving-its-thread-ends-its-word-unknown ()
  "A non-local exit that leaves the handler — here through its thread's own abort restart — ends
the worker, and the word ends :unknown; a replacement serves the next word."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :leave) (payload)
      (declare (ignore payload))
      (invoke-restart (car (last (compute-restarts)))))
    (define-operation (server :echo) (payload) payload)
    (let ((carrier (make-in-image-carrier :client client :server server)))
      (is (eq :unknown (completion-ended (vox-submit carrier (make-word :leave nil)))))
      (is (eql 2 (outcome (vox-submit carrier (make-word :echo 2))))))))

(def-test an-endpoint-serves-with-its-workers-at-once ()
  "An endpoint with two workers serves two words at once, from carriers of two clients: each
handler waits until the other has started."
  (with-test-endpoints ((server :name :server :workers 2) (one :name :one) (two :name :two))
    (let ((gates (vector (make-gate) (make-gate))))
      (define-operation (server :meet) (payload)
        (open-gate (aref gates payload))
        (if (pass-gate (aref gates (- 1 payload)) 2) payload :alone))
      (let ((first (vox-submit (make-in-image-carrier :client one :server server)
                               (make-word :meet 0)))
            (second (vox-submit (make-in-image-carrier :client two :server server)
                                (make-word :meet 1))))
        (is (equal '(0 1) (list (outcome first) (outcome second))))
        (is (= 2 (length (endpoint-workers server))))))))

(def-test stopping-an-endpoint-cancels-its-queued-words ()
  "Stopping an endpoint lets its workers finish the words they serve, resolves the words still
queued :cancelled, and stops the workers; a later submission starts them again."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((gate (make-gate))
          (started (make-gate)))
      (define-operation (server :held) (payload)
        (open-gate started)
        (pass-gate gate)
        payload)
      (let* ((carrier (make-in-image-carrier :client client :server server))
             (running (vox-submit carrier (make-word :held 1)))
             (queued (progn (pass-gate started) (vox-submit carrier (make-word :held 2))))
             (stopper (bt2:make-thread (lambda () (stop-endpoint server)))))
        (is (eq :cancelled (completion-ended queued)))
        (open-gate gate)
        (bt2:join-thread stopper)
        (is (eql 1 (outcome running)))
        (is (null (endpoint-workers server)))
        (open-gate gate)
        (is (eql 3 (outcome (vox-submit carrier (make-word :held 3)))))))))

(def-test immediate-mode-serves-on-the-submitting-thread ()
  "A carrier in immediate mode serves each word on the submitting thread before VOX-SUBMIT
returns, with the same checks and copies, and starts no worker."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :where :payload :integer) (payload)
      (list payload (bt2:thread-name (bt2:current-thread))))
    (let* ((carrier (make-in-image-carrier :client client :server server :immediate t))
           (done (vox-submit carrier (make-word :where 1)))
           (refused (vox-submit carrier (make-word :where "one"))))
      (is-true (vox-resolved-p done))
      (is (equal (list 1 (bt2:thread-name (bt2:current-thread))) (vox-await done)))
      (is (eq :refused (completion-status refused)))
      (is (null (endpoint-workers server))))))
