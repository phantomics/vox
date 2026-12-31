;;;; test/test-chains.lisp — Conformance: chains carried out in order (VOX-D10,
;;;; VOX-DRAFT-foundation-log-D12).
;;;;
;;;; Conformance tests, defined for every carrier of *CONFORMANCE-CARRIERS*, on worker threads:
;;;; each chain is served by the serving endpoint's one worker.

(in-package #:vox-tests)
(in-conformance-topic chains)

(defun make-ledger-server (endpoint)
  "Define on ENDPOINT the operations :post, which records its payload and returns it, and :fail,
which signals an error. Return a function of no arguments giving what was posted, in order."
  (let ((posted '())
        (lock (bt2:make-lock)))
    (define-operation (endpoint :post) (payload)
      (bt2:with-lock-held (lock) (push payload posted))
      payload)
    (define-operation (endpoint :fail) (payload)
      (declare (ignore payload))
      (error "This word fails."))
    (lambda () (bt2:with-lock-held (lock) (reverse posted)))))

(def-conformance-test a-chain-is-carried-out-in-order
  "The words of a chain are carried out in order, and each completes with its own result."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((posted (make-ledger-server server))
          (carrier (make-test-carrier :client client :server server)))
      (let ((completions (vox-submit carrier (loop for i below 10 collect (make-word :post i)))))
        (is (= 10 (length completions)))
        (is (equal (loop for i below 10 collect i) (mapcar #'outcome completions)))
        (is (equal (loop for i below 10 collect i) (funcall posted)))))))

(def-conformance-test submitting-a-chain-sets-its-flags
  "Each word of a submitted chain but the last carries the chain flag; the last does not."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (make-ledger-server server)
    (let* ((carrier (make-test-carrier :client client :server server))
           (words (list (make-word :post 1) (make-word :post 2) (make-word :post 3 :chain t))))
      (mapc #'completion-ended (vox-submit carrier words))
      (is (equal '(t t nil) (mapcar #'word-chained-p words))))))

(def-conformance-test a-failed-word-skips-the-words-after-it
  "When a word of a chain fails, the words before it have taken effect, and every word after it
completes :skipped, naming the word that ended the chain; nothing is undone."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let* ((posted (make-ledger-server server))
           (carrier (make-test-carrier :client client :server server))
           (failing (make-word :fail nil))
           (completions (vox-submit carrier (list (make-word :post 1) (make-word :post 2) failing
                                                  (make-word :post 4) (make-word :post 5)))))
      (is (equal '(:succeeded :succeeded :failed :skipped :skipped)
                 (mapcar #'completion-ended completions)))
      (is (equal '(1 2) (funcall posted)))
      (assert-that (completion-detail (fourth completions))
                   (has-plist-entries :ended-by (word-id failing) :operation :post))
      (assert-that (completion-detail (fourth completions)) (hasnt-plist-keys :code)))))

(def-conformance-test a-word-refused-when-it-starts-ends-the-chain
  "A word refused when its turn comes — here, its payload not of its shape — ends the chain like
a failure: the words before it have run, and those after are skipped."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((posted (make-ledger-server server)))
      (define-operation (server :strict :payload :integer) (payload) payload)
      (let* ((carrier (make-test-carrier :client client :server server))
             (completions (vox-submit carrier (list (make-word :post 1) (make-word :strict "two")
                                                    (make-word :post 3)))))
        (is (equal '(:succeeded :refused :skipped) (mapcar #'completion-ended completions)))
        (is (equal '(1) (funcall posted)))))))

(def-conformance-test a-chain-refused-at-receipt-runs-no-word
  "If any word of a chain is refused when the chain is received — its operation unknown, or its
payload outside Datum — that word is :refused and every other word, before or after it, is
:skipped naming it: none runs, not even the words before it."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((posted (make-ledger-server server))
          (carrier (make-test-carrier :client client :server server)))
      (dolist (bad (list (make-word :nothing nil) (make-word :post (list #'car))))
        (let ((completions (vox-submit carrier (list (make-word :post 1) bad (make-word :post 3)))))
          (is (equal '(:skipped :refused :skipped) (mapcar #'completion-ended completions)))
          (assert-that (completion-detail (first completions))
                       (has-plist-entries :ended-by (word-id bad)))))
      (is (null (funcall posted))))))
