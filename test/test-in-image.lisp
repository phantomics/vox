;;;; test/test-in-image.lisp — The in-image carrier's own behaviour (VOX-D9,
;;;; VOX-DRAFT-foundation-log-D10, VOX-DRAFT-foundation-log-D11).
;;;;
;;;; Threaded tests, but for the last, which runs a carrier in immediate mode: what the in-image
;;;; carrier and its endpoints do that the conformance suite does not ask of every carrier —
;;;; their defaults, named and parallel workers, stopping, and immediate mode.

(in-package #:vox-tests)
(in-suite in-image)

(def-test a-carrier-has-the-default-places ()
  "An in-image carrier has 256 places for words, 256 for completions, and a chain limit of 64,
and refuses a chain limit no chain could be admitted under."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (assert-that (make-in-image-carrier :client client :server server)
                 (has-accessors 'carrier-capacity 256 'carrier-completion-capacity 256
                                'carrier-chain-limit 64 'carrier-immediate-p nil))
    (signals error (make-in-image-carrier :client client :server server :capacity 8))))

(def-test a-word-is-served-by-a-worker-named-for-its-endpoint ()
  "A word is served by a worker thread of the serving endpoint, named for it."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :where) (payload)
      (declare (ignore payload))
      (bt2:thread-name (bt2:current-thread)))
    (let ((carrier (make-in-image-carrier :client client :server server)))
      (is (equal "Vox worker server" (vox-await (vox-submit carrier (make-word :where nil))))))))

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
