;;;; test/test-systems.lisp — The systems and the behaviour of their dependencies Vox relies on.
;;;;
;;;; Pure tests within one thread, except that the timed pop waits a fiftieth of a second. They
;;;; pin what VOX-D2 adopts: bordeaux-threads through its bt2 interface, and lparallel's unbounded
;;;; queues, whose pushes never wait and whose timed pop returns at its timeout.

(in-package #:vox-tests)
(in-suite systems)

(def-test bt2-provides-the-carriers-primitives ()
  "bordeaux-threads's bt2 interface is loaded, with the threads, locks, and condition variables
the carriers are built from."
  (is-true (find-package '#:bt2))
  (dolist (name '("MAKE-THREAD" "JOIN-THREAD" "MAKE-LOCK" "WITH-LOCK-HELD"
                  "MAKE-CONDITION-VARIABLE" "CONDITION-WAIT" "CONDITION-NOTIFY"))
    (is (fboundp (find-symbol name '#:bt2)) "bt2 lacks ~a" name)))

(def-test lparallel-queue-is-first-in-first-out ()
  "An unbounded lparallel queue gives its items back in the order they were pushed."
  (let ((queue (lparallel.queue:make-queue)))
    (dolist (item '(:a :b :c))
      (lparallel.queue:push-queue item queue))
    (is (equal '(:a :b :c)
               (loop repeat 3 collect (lparallel.queue:pop-queue queue))))))

(def-test lparallel-unbounded-queue-is-never-full ()
  "An unbounded lparallel queue accepts every push without waiting, so the carrier's bound is
Vox's own admission count and not the queue's."
  (let ((queue (lparallel.queue:make-queue)))
    (dotimes (i 1000)
      (lparallel.queue:push-queue i queue))
    (is-false (lparallel.queue:queue-full-p queue))
    (is (= 1000 (lparallel.queue:queue-count queue)))))

(def-test lparallel-timed-pop-returns-at-its-timeout ()
  "A timed pop from an empty lparallel queue returns no item, and says so, once its timeout
passes, so a worker waiting for words can also notice a deadline or a stop."
  (let ((queue (lparallel.queue:make-queue)))
    (multiple-value-bind (item presentp)
        (lparallel.queue:try-pop-queue queue :timeout 0.02)
      (is (null item))
      (is-false presentp))))
