;;;; test/test-cancellation.lisp — Withdrawing words that have not started (VOX-D7, VOX-D20,
;;;; VOX-DRAFT-foundation-log-D13).
;;;;
;;;; Threaded tests: a handler held at a gate occupies the one worker, so that the words behind
;;;; it have not started when the test cancels them.

(in-package #:vox-tests)
(in-suite cancellation)

(defun define-held-and-noted (endpoint gate started)
  "Define on ENDPOINT :held, which passes STARTED then waits at GATE, and :note, which records its
payload. Return a function giving the payloads noted."
  (let ((noted '()))
    (define-operation (endpoint :held) (payload)
      (open-gate started)
      (pass-gate gate)
      payload)
    (define-operation (endpoint :note) (payload)
      (push payload noted)
      payload)
    (lambda () (reverse noted))))

(def-test a-word-that-has-not-started-is-withdrawn ()
  "VOX-CANCEL withdraws a word waiting behind another: it completes :cancelled, its handler never
runs, and VOX-CANCEL returns true."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((gate (make-gate))
           (started (make-gate))
           (noted (define-held-and-noted server gate started))
           (carrier (make-in-image-carrier :client client :server server))
           (running (vox-submit carrier (make-word :held nil))))
      (pass-gate started)
      (let ((waiting (vox-submit carrier (make-word :note 1))))
        (is-true (vox-cancel waiting))
        (is (eq :cancelled (completion-status waiting)))
        (assert-that (completion-detail waiting) (hasnt-plist-keys :code))
        (open-gate gate)
        (completion-ended running)
        (is (null (funcall noted)))))))

(def-test a-running-or-ended-word-is-not-withdrawn ()
  "VOX-CANCEL returns false for a word already running, which finishes, and for one that has
ended."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((gate (make-gate))
           (started (make-gate))
           (carrier (make-in-image-carrier :client client :server server)))
      (define-held-and-noted server gate started)
      (let ((running (vox-submit carrier (make-word :held :done))))
        (pass-gate started)
        (is-false (vox-cancel running))
        (open-gate gate)
        (is (eq :done (outcome running)))
        (is-false (vox-cancel running))))))

(def-test cancelling-a-chained-word-ends-its-chain ()
  "Cancelling a word of a chain that has not started ends the chain there: the words before it
run, and those after it are skipped, naming it."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((gate (make-gate))
           (started (make-gate))
           (noted (define-held-and-noted server gate started))
           (carrier (make-in-image-carrier :client client :server server))
           (completions (vox-submit carrier (list (make-word :held nil) (make-word :note 2)
                                                  (make-word :note 3)))))
      (pass-gate started)
      (is-true (vox-cancel (second completions)))
      (open-gate gate)
      (is (equal '(:succeeded :cancelled :skipped) (mapcar #'completion-ended completions)))
      (assert-that (completion-detail (third completions))
                   (has-plist-entries :ended-by (word-id (completion-word (second completions)))))
      (is (null (funcall noted))))))

(defclass test-uncancellable-endpoint (endpoint) ()
  (:documentation "An endpoint that authorizes no cancellation."))

(defmethod authorize-cancellation ((endpoint test-uncancellable-endpoint) request context)
  (declare (ignore request context))
  nil)

(def-test cancellation-is-authorized-by-the-serving-endpoint ()
  "An endpoint that does not authorize a cancellation keeps the word: VOX-CANCEL returns false,
and the word runs."
  (let ((server (make-instance 'test-uncancellable-endpoint :name :server
                                                            :registry (make-test-registry)
                                                            :profile *datum-profile*)))
    (with-test-endpoints ((client :name :client))
      (unwind-protect
           (let* ((gate (make-gate))
                  (started (make-gate))
                  (noted (define-held-and-noted server gate started))
                  (carrier (make-in-image-carrier :client client :server server))
                  (running (vox-submit carrier (make-word :held nil))))
             (pass-gate started)
             (let ((waiting (vox-submit carrier (make-word :note 1))))
               (is-false (vox-cancel waiting))
               (open-gate gate)
               (is (eql 1 (outcome waiting)))
               (completion-ended running)
               (is (equal '(1) (funcall noted)))))
        (stop-endpoint server)))))
