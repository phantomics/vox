;;;; test/test-admission.lisp — Conformance: admission to a carrier (VOX-D7, VOX-D9, VOX-D10,
;;;; VOX-DRAFT-foundation-log-D10).
;;;;
;;;; Conformance tests, defined for every carrier of *CONFORMANCE-CARRIERS*, on worker threads: a
;;;; handler held at a gate occupies the one worker while the test fills the carrier's places. The
;;;; timeouts tested are of a twentieth of a second.

(in-package #:vox-tests)
(in-conformance-topic admission)

(defun define-held (endpoint gate &optional started)
  "Define on ENDPOINT the operation :held, which passes STARTED, if given, then waits at GATE."
  (define-operation (endpoint :held) (payload)
    (when started (open-gate started))
    (pass-gate gate)
    payload))

(def-conformance-test a-full-carrier-times-out-and-queues-nothing
  "When no place is free, VOX-SUBMIT waits for one within its timeout, then signals VOX-TIMEOUT
and queues nothing: the word never runs."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((gate (make-gate))
          (started (make-gate))
          (carrier (make-test-carrier :client client :server server :capacity 1
                                          :completion-capacity 2 :chain-limit 1)))
      (define-held server gate started)
      (let ((running (vox-submit carrier (make-word :held 1))))
        (pass-gate started)
        (let ((waiting (vox-submit carrier (make-word :held 2))))
          (assert-that (handler-case (vox-submit carrier (make-word :held 3) :timeout 0.05)
                         (vox-timeout (condition) condition))
                       (instance-of 'vox-timeout (has-accessors 'vox-timeout-waiting-for
                                                                :admission)))
          (open-gate gate 2)
          (is (equal '(1 2) (list (outcome running) (outcome waiting))))
          (is (null (lparallel.queue:try-pop-queue gate))))))))

(def-conformance-test admission-waits-for-a-place-to-open
  "A submission waiting for a place is admitted when one opens within its timeout."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((gate (make-gate))
          (started (make-gate))
          (carrier (make-test-carrier :client client :server server :capacity 1
                                          :completion-capacity 1 :chain-limit 1)))
      (define-held server gate started)
      (let ((running (vox-submit carrier (make-word :held 1))))
        (pass-gate started)
        (let ((opener (bt2:make-thread (lambda () (open-gate gate 2)))))
          (is (eql 2 (outcome (vox-submit carrier (make-word :held 2) :timeout 5))))
          (bt2:join-thread opener))
        (is (eql 1 (outcome running)))))))

(def-conformance-test a-chain-is-admitted-whole-or-not-at-all
  "A chain is admitted only when places are free for all its words: with one place taken of
three, a chain of three times out, and none of its words runs."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((gate (make-gate))
          (started (make-gate))
          (ran '())
          (carrier (make-test-carrier :client client :server server :capacity 3
                                          :completion-capacity 3 :chain-limit 3)))
      (define-held server gate started)
      (define-operation (server :note) (payload) (push payload ran) payload)
      (let ((running (vox-submit carrier (make-word :held 0))))
        (pass-gate started)
        (signals vox-timeout (vox-submit carrier (list (make-word :note 1) (make-word :note 2)
                                                      (make-word :note 3))
                                         :timeout 0.05))
        (open-gate gate)
        (outcome running)
        (is (null ran))))))

(def-conformance-test admission-may-be-awaited-again-or-abandoned
  "A submission that times out offers WAIT-AGAIN, which waits for places again, and ABORT, which
abandons it, returning NIL."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((gate (make-gate))
          (started (make-gate))
          (carrier (make-test-carrier :client client :server server :capacity 1
                                          :completion-capacity 1 :chain-limit 1)))
      (define-held server gate started)
      (let ((running (vox-submit carrier (make-word :held 1))))
        (pass-gate started)
        (is (null (handler-bind ((vox-timeout (lambda (c) (declare (ignore c))
                                                (invoke-restart 'abort))))
                    (vox-submit carrier (make-word :held 2) :timeout 0.05))))
        (let ((admitted (handler-bind ((vox-timeout (lambda (c) (declare (ignore c))
                                                      (open-gate gate 2)
                                                      (invoke-restart 'wait-again))))
                          (vox-submit carrier (make-word :held 3) :timeout 0.05))))
          (is (eql 1 (outcome running)))
          (is (eql 3 (outcome admitted))))))))

(def-conformance-test unawaited-completions-hold-no-places
  "A completion is written into the completion object as soon as its word ends, whether or not
anyone awaits it, so words left unawaited never fill the carrier: many more words than it has
places pass through it in turn (VOX-D7)."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :echo) (payload) payload)
    (let* ((carrier (make-test-carrier :client client :server server :capacity 2
                                           :completion-capacity 2 :chain-limit 1))
           (completions (loop for i below 50
                              collect (vox-submit carrier (make-word :echo i) :timeout 5))))
      (is (equal (make-list 50 :initial-element :succeeded)
                 (mapcar #'completion-ended completions)))
      (is (equal (loop for i below 50 collect i) (mapcar #'completion-result completions))))))

(def-conformance-test a-chain-past-the-limit-is-refused
  "A chain longer than the carrier's chain limit is refused when it is submitted."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (define-operation (server :echo) (payload) payload)
    (let ((carrier (make-test-carrier :client client :server server :chain-limit 2)))
      (signals error (vox-submit carrier (list (make-word :echo 1) (make-word :echo 2)
                                               (make-word :echo 3)))))))

(def-conformance-test abandoned-completions-hold-no-places
  "A completion abandoned by ABORT from VOX-AWAIT leaves its word to run, and when the word ends
its places are released: many more abandoned words than the carrier has places pass through it
in turn, each ending as it would have (VOX-D7)."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((gate (make-gate))
          (carrier (make-test-carrier :client client :server server :capacity 2
                                      :completion-capacity 2 :chain-limit 1)))
      (define-operation (server :held) (payload)
        (pass-gate gate)
        payload)
      (let ((abandoned
              (loop for i below 10
                    collect (let ((done (vox-submit carrier (make-word :held i) :timeout 5)))
                              (is (null (handler-bind ((vox-timeout
                                                         (lambda (condition)
                                                           (declare (ignore condition))
                                                           (invoke-restart 'abort))))
                                          (vox-await done :timeout 0.01))))
                              (open-gate gate)
                              done))))
        (is (equal (make-list 10 :initial-element :succeeded)
                   (mapcar #'completion-ended abandoned)))
        (is (equal (loop for i below 10 collect i) (mapcar #'completion-result abandoned)))))))
