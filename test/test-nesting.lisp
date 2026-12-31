;;;; test/test-nesting.lisp — Conformance: calls made from handlers (VOX-D19,
;;;; VOX-DRAFT-foundation-log-D12).
;;;;
;;;; Conformance tests, defined for every carrier of *CONFORMANCE-CARRIERS*, on worker threads and
;;;; never in immediate mode: every endpoint has one worker, so that a nested
;;;; call that waited for a worker its own call holds would deadlock, and the test would end
;;;; only at its timeouts.

(in-package #:vox-tests)
(in-conformance-topic nesting)

(def-conformance-test a-handlers-call-to-its-own-endpoint-runs-inline
  "A handler that submits a word to its own endpoint and awaits it does not wait for the worker
it holds: the word runs at once on the same thread, and is resolved before VOX-SUBMIT returns."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((itself (make-test-carrier :client server :server server))
          (inner-thread nil))
      (define-operation (server :inner) (payload)
        (setf inner-thread (bt2:current-thread))
        payload)
      (define-operation (server :outer) (payload)
        (let ((done (vox-submit itself (make-word :inner payload))))
          (list (vox-resolved-p done) (vox-await done)
                (eq inner-thread (bt2:current-thread)))))
      (is (equal '(t 7 t)
                 (outcome (vox-submit (make-test-carrier :client client :server server)
                                      (make-word :outer 7))
                          :timeout 2))))))

(def-conformance-test a-cycle-between-two-endpoints-does-not-deadlock
  "Endpoint A's handler calls B, whose handler calls A back: B's word is served by B's worker,
and A's, since A is already in the call, inline on B's worker."
  (with-test-endpoints ((a :name :a) (b :name :b) (client :name :client))
    (let ((a-to-b (make-test-carrier :client a :server b))
          (b-to-a (make-test-carrier :client b :server a)))
      (define-operation (a :leaf) (payload) (list :leaf payload))
      (define-operation (b :middle) (payload)
        (list :middle (vox-await (vox-submit b-to-a (make-word :leaf payload)))))
      (define-operation (a :top) (payload)
        (list :top (vox-await (vox-submit a-to-b (make-word :middle payload)))))
      (is (equal '(:top (:middle (:leaf 1)))
                 (outcome (vox-submit (make-test-carrier :client client :server a)
                                      (make-word :top 1))
                          :timeout 2))))))

(def-conformance-test a-call-graph-across-several-endpoints-completes
  "A call graph of three endpoints, each calling the next and the last calling the first, with
the first calling the second twice in flight, completes on one worker each."
  (with-test-endpoints ((a :name :a) (b :name :b) (c :name :c) (client :name :client))
    (let ((a-to-b (make-test-carrier :client a :server b))
          (b-to-c (make-test-carrier :client b :server c))
          (c-to-a (make-test-carrier :client c :server a)))
      (define-operation (a :base) (payload) (* 2 payload))
      (define-operation (c :third) (payload)
        (vox-await (vox-submit c-to-a (make-word :base payload))))
      (define-operation (b :second) (payload)
        (1+ (vox-await (vox-submit b-to-c (make-word :third payload)))))
      (define-operation (a :first) (payload)
        (let ((x (vox-submit a-to-b (make-word :second payload)))
              (y (vox-submit a-to-b (make-word :second (1+ payload)))))
          (list (vox-await x) (vox-await y))))
      (is (equal '(21 23) (outcome (vox-submit (make-test-carrier :client client :server a)
                                               (make-word :first 10))
                                   :timeout 2))))))

(def-conformance-test a-nested-call-inherits-the-deadline-and-the-path
  "A word a handler submits is given no later a deadline than the word the handler serves, and
its call context records the endpoints the call has passed through."
  (with-test-endpoints ((a :name :a) (b :name :b) (client :name :client))
    (let ((a-to-b (make-test-carrier :client a :server b))
          (outer-deadline (deadline-after 5))
          (seen nil))
      (define-operation (b :inner) (payload)
        (declare (ignore payload))
        (setf seen (vox-context))
        nil)
      (define-operation (a :outer) (payload)
        (declare (ignore payload))
        (let* ((*default-deadline* 60)
               (inner (vox-submit a-to-b (make-word :inner nil))))
          (vox-await inner)
          (completion-deadline inner)))
      (let ((inner-deadline (outcome (vox-submit (make-test-carrier :client client :server a)
                                                 (make-word :outer nil :deadline outer-deadline))
                                     :timeout 2)))
        (is (= outer-deadline inner-deadline))
        (assert-that seen (has-accessors 'call-context-deadline outer-deadline
                                         'call-context-submitter a
                                         'call-context-path (list client a b)))))))

(def-conformance-test a-handlers-wait-ends-at-its-own-deadline
  "Within a handler, VOX-AWAIT waits no longer than the deadline of the word the handler serves,
even for a word whose own deadline is later."
  (with-test-endpoints ((a :name :a) (b :name :b) (client :name :client))
    (let ((gate (make-gate))
          (a-to-b (make-test-carrier :client a :server b)))
      (define-operation (b :held) (payload) (declare (ignore payload)) (pass-gate gate))
      (define-operation (a :impatient) (payload)
        (declare (ignore payload))
        (handler-case (vox-await (vox-submit a-to-b (make-word :held nil
                                                               :deadline (deadline-after 60))))
          (vox-timeout () :gave-up)))
      (is (eq :gave-up (outcome (vox-submit (make-test-carrier :client client :server a)
                                            (make-word :impatient nil
                                                       :deadline (deadline-after 0.1)))
                                :timeout 2)))
      (open-gate gate))))
