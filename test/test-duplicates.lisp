;;;; test/test-duplicates.lisp — Duplicates suppressed where an operation promises it (VOX-D17,
;;;; VOX-D18, VOX-DRAFT-foundation-log-D7, VOX-DRAFT-foundation-log-D14).
;;;;
;;;; Threaded tests. A duplicate is the same word submitted again, under its own identifier. The
;;;; test of retention sleeps a sixteenth of a second, since what it tests is the passing of
;;;; time; no other test sleeps.

(in-package #:vox-tests)
(in-suite duplicates)

(defun define-counted-post (endpoint &rest options)
  "Define on ENDPOINT the effecting operation :post, with OPTIONS, which counts its calls and
returns the count with its payload. Return a function giving the count."
  (let ((calls 0)
        (lock (bt2:make-lock)))
    (install-operation-for-test endpoint :post
                                (lambda (payload)
                                  (list payload (bt2:with-lock-held (lock) (incf calls))))
                                options)
    (lambda () calls)))

(defun install-operation-for-test (endpoint name handler options)
  (install-operation endpoint (apply #'make-operation name handler options)))

(def-test a-duplicate-receives-the-originals-outcome ()
  "A word submitted again to an operation that suppresses duplicates is not run again: it
receives the original's status and result, copied afresh."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((calls (define-counted-post server :suppress-duplicates t))
          (carrier (make-in-image-carrier :client client :server server))
          (word (make-word :post "entry")))
      (let ((original (outcome (vox-submit carrier word)))
            (duplicate (outcome (vox-submit carrier word))))
        (is (equal '("entry" 1) original))
        (is (equal original duplicate))
        (is (not (eq (first original) (first duplicate))))
        (is (= 1 (funcall calls)))))))

(def-test only-operations-that-promise-it-suppress-duplicates ()
  "An operation that does not declare suppression runs a word each time it is submitted."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((calls (define-counted-post server))
          (carrier (make-in-image-carrier :client client :server server))
          (word (make-word :post "entry")))
      (outcome (vox-submit carrier word))
      (outcome (vox-submit carrier word))
      (is (= 2 (funcall calls))))))

(def-test identifiers-are-kept-for-each-submitter-apart ()
  "Two submitters' words of the same identifier are not duplicates of one another."
  (with-test-endpoints ((server :name :server) (one :name :one) (two :name :two))
    (let ((calls (define-counted-post server :suppress-duplicates t)))
      (outcome (vox-submit (make-in-image-carrier :client one :server server)
                           (make-word :post 1)))
      (outcome (vox-submit (make-in-image-carrier :client two :server server)
                           (make-word :post 1)))
      (is (= 2 (funcall calls))))))

(defclass test-gated-endpoint (endpoint)
  ((open :initform nil :accessor test-gated-open))
  (:documentation "An endpoint that authorizes words only once it is opened."))

(defmethod authorize ((endpoint test-gated-endpoint) context operation)
  (declare (ignore context operation))
  (test-gated-open endpoint))

(def-test a-refused-word-is-not-recorded ()
  "A word refused when it starts did not run, so its record is removed: submitted again once it
would be authorized, it runs."
  (let ((server (make-instance 'test-gated-endpoint :name :server :registry (make-test-registry)
                                                    :profile *datum-profile*)))
    (with-test-endpoints ((client :name :client))
      (unwind-protect
           (let ((calls (define-counted-post server :suppress-duplicates t))
                 (carrier (make-in-image-carrier :client client :server server))
                 (word (make-word :post "entry")))
             (is (eq :refused (nth-value 1 (outcome (vox-submit carrier word)))))
             (setf (test-gated-open server) t)
             (is (equal '("entry" 1) (outcome (vox-submit carrier word))))
             (is (= 1 (funcall calls))))
        (stop-endpoint server)))))

(def-test a-duplicate-of-a-running-word-receives-its-outcome-when-it-ends ()
  "A duplicate arriving while the original runs waits for it, and receives its outcome when it
ends, without running."
  (with-test-endpoints ((server :name :server :workers 2) (client :name :client))
    (let ((gate (make-gate))
          (started (make-gate))
          (calls 0))
      (install-operation-for-test server :post
                                  (lambda (payload)
                                    (incf calls)
                                    (open-gate started)
                                    (pass-gate gate)
                                    payload)
                                  '(:suppress-duplicates t))
      (let* ((carrier (make-in-image-carrier :client client :server server))
             (word (make-word :post "entry"))
             (original (vox-submit carrier word)))
        (pass-gate started)
        (let ((duplicate (vox-submit carrier word)))
          (open-gate gate)
          (is (equal '("entry" "entry") (list (outcome original) (outcome duplicate))))
          (is (= 1 calls)))))))

(def-test a-duplicate-whose-deadline-passes-first-is-unknown ()
  "A duplicate whose deadline passes while the original still runs ends :unknown, since the
original may by then have taken effect."
  (with-test-endpoints ((server :name :server :workers 2) (client :name :client))
    (let ((gate (make-gate))
          (started (make-gate)))
      (install-operation-for-test server :post
                                  (lambda (payload)
                                    (open-gate started)
                                    (pass-gate gate)
                                    payload)
                                  '(:suppress-duplicates t))
      (let* ((carrier (make-in-image-carrier :client client :server server))
             (word (make-word :post "entry"))
             (original (vox-submit carrier word)))
        (pass-gate started)
        (let ((duplicate (let ((*default-deadline* 0.05)) (vox-submit carrier word))))
          (is (eq :unknown (completion-ended duplicate)))
          (open-gate gate)
          (is (equal "entry" (outcome original))))))))

(def-test identifiers-are-forgotten-after-their-retention ()
  "Once an operation's retention has passed since a word ended, the word submitted again runs
again."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((calls (define-counted-post server :suppress-duplicates 0.05))
          (carrier (make-in-image-carrier :client client :server server))
          (word (make-word :post "entry")))
      (outcome (vox-submit carrier word))
      (sleep 0.0625)
      (is (equal '("entry" 2) (outcome (vox-submit carrier word))))
      (is (= 2 (funcall calls))))))

(def-test retrying-a-word-that-suppresses-duplicates-does-not-run-it-again ()
  "RETRY-SUBMISSION is offered for a failed effecting word whose operation suppresses
duplicates, and the retry receives the recorded outcome rather than running the word again."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((calls 0)
          (retries 0))
      (install-operation-for-test server :post
                                  (lambda (payload)
                                    (declare (ignore payload))
                                    (incf calls)
                                    (error "It failed after taking effect."))
                                  '(:suppress-duplicates t))
      (let ((carrier (make-in-image-carrier :client client :server server)))
        (is (null (handler-bind ((vox-remote-error
                                   (lambda (condition)
                                     (declare (ignore condition))
                                     (if (= 1 (incf retries))
                                         (invoke-restart 'retry-submission)
                                         (invoke-restart 'abort)))))
                    (vox-await (vox-submit carrier (make-word :post nil))))))
        (is (= 2 retries))
        (is (= 1 calls))))))
