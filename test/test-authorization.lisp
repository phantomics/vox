;;;; test/test-authorization.lisp — Conformance: authorization decided apart (VOX-D20,
;;;; VOX-DRAFT-foundation-log-D8, VOX-DRAFT-foundation-log-D15).
;;;;
;;;; Conformance tests, defined for every carrier of *CONFORMANCE-CARRIERS*, on worker threads.
;;;; VOX-D20 has the suite test apart the authorization of an operation, of the object or session
;;;; a word names, and of access to a buffer; that of cancellation is tested with cancellation.
;;;; Each endpoint below decides one of them, from the call context it is given.

(in-package #:vox-tests)
(in-conformance-topic authorization)

(defun authority-entry (context key)
  "The value under KEY of the plist the word's authority is in CONTEXT, or NIL."
  (let ((authority (call-context-authority context)))
    (and (listp authority) (getf authority key))))

(defclass test-session-endpoint (endpoint)
  ((sessions :initarg :sessions :initform '() :reader test-sessions))
  (:documentation "An endpoint that authorizes a word whose authority names a live session."))

(defmethod authorize ((endpoint test-session-endpoint) context operation)
  (declare (ignore operation))
  (let ((session (authority-entry context :session)))
    (and session (member session (test-sessions endpoint) :test #'equal) t)))

(defclass test-account-endpoint (endpoint) ()
  (:documentation "An endpoint that authorizes a word naming an account its authority holds."))

(defmethod authorize ((endpoint test-account-endpoint) context operation)
  (declare (ignore operation))
  (let ((account (getf (word-payload (call-context-word context)) :account)))
    (and (member account (authority-entry context :accounts) :test #'equal) t)))

(defclass test-buffer-endpoint (endpoint) ()
  (:documentation "An endpoint that authorizes a word whose buffers its authority all grants."))

(defmethod authorize ((endpoint test-buffer-endpoint) context operation)
  (declare (ignore operation))
  (let ((granted (authority-entry context :buffers)))
    (every (lambda (buffer) (member buffer granted)) (word-buffers (call-context-word context)))))

(defun define-noting-operation (endpoint)
  "Define on ENDPOINT the operation :act, which notes each payload it runs on. Return a function
giving the payloads noted."
  (let ((noted '()))
    (define-operation (endpoint :act) (payload)
      (push payload noted)
      payload)
    (lambda () (reverse noted))))

(def-conformance-test an-operation-is-authorized-by-the-token-it-requires
  "An operation that requires a token runs for a word whose authority grants it, and refuses one
whose authority does not, with :unauthorized, without running."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((ran 0))
      (define-operation (server :trade :authority :trader) (payload) (incf ran) payload)
      (let ((carrier (make-test-carrier :client client :server server)))
        (is (eql 1 (outcome (vox-submit carrier (make-word :trade 1 :authority '(:trader))))))
        (is (eq :refused (nth-value 1 (outcome (vox-submit carrier
                                                           (make-word :trade 2
                                                                      :authority :viewer))))))
        (is (= 1 ran))))))

(def-conformance-test a-session-is-authorized-by-the-serving-endpoint
  "An endpoint may authorize by the session a word's authority names: a word of a live session
runs, and one of another, or of none, is refused, whatever its operation."
  (with-test-endpoints ((server :name :server :class 'test-session-endpoint
                                :sessions '("live"))
                        (client :name :client))
    (let ((noted (define-noting-operation server))
          (carrier (make-test-carrier :client client :server server)))
      (is (eql 1 (outcome (vox-submit carrier (make-word :act 1 :authority '(:session "live"))))))
      (dolist (authority '((:session "ended") nil))
        (assert-that (completion-detail
                      (let ((done (vox-submit carrier (make-word :act 2 :authority authority))))
                        (completion-ended done)
                        done))
                     (has-plist-entries :code :unauthorized)))
      (is (equal '(1) (funcall noted))))))

(def-conformance-test an-object-a-word-names-is-authorized-apart-from-its-operation
  "An endpoint may authorize by the object a word's payload names: under one authority and for
one operation, a word naming an account the authority holds runs, and one naming another is
refused."
  (with-test-endpoints ((server :name :server :class 'test-account-endpoint)
                        (client :name :client))
    (let ((noted (define-noting-operation server))
          (carrier (make-test-carrier :client client :server server))
          (authority '(:accounts ("A-1"))))
      (is (equal '(:account "A-1")
                 (outcome (vox-submit carrier (make-word :act '(:account "A-1")
                                                         :authority authority)))))
      (is (eq :refused (nth-value 1 (outcome (vox-submit carrier
                                                         (make-word :act '(:account "B-2")
                                                                    :authority authority))))))
      (is (equal '((:account "A-1")) (funcall noted))))))

(def-conformance-test buffer-access-is-authorized-apart-from-its-operation
  "An endpoint may authorize by the buffers a word refers to: a word whose buffers its authority
all grants runs, and one referring to another buffer is refused."
  (with-test-endpoints ((server :name :server :class 'test-buffer-endpoint)
                        (client :name :client))
    (let ((noted (define-noting-operation server))
          (carrier (make-test-carrier :client client :server server))
          (authority '(:buffers (:buffer-1 :buffer-2))))
      (is (eql 1 (outcome (vox-submit carrier (make-word :act 1 :buffers '(:buffer-1 :buffer-2)
                                                            :authority authority)))))
      (is (eq :refused (nth-value 1 (outcome (vox-submit carrier
                                                         (make-word :act 2
                                                                    :buffers '(:buffer-1 :buffer-3)
                                                                    :authority authority))))))
      (is (equal '(1) (funcall noted))))))

(def-conformance-test the-word-authorized-is-the-word-as-received
  "The word in the call context is the word as the serving endpoint received it, not the
submitter's: its payload and authority are copies, so that what is authorized cannot change
after it is decided; its identifier, operation, and buffers are the submitter's."
  (with-test-endpoints ((server :name :server) (client :name :client))
    (let ((seen nil))
      (define-operation (server :look) (payload)
        (declare (ignore payload))
        (setf seen (call-context-word (vox-context)))
        nil)
      (let* ((carrier (make-test-carrier :client client :server server))
             (word (make-word :look (list :account "A-1") :buffers '(:buffer-1)
                                                          :authority (list :accounts '("A-1")))))
        (outcome (vox-submit carrier word))
        (assert-that seen (instance-of 'word
                                       (has-accessors 'word-id (word-id word)
                                                      'word-operation :look
                                                      'word-payload '(:account "A-1")
                                                      'word-buffers '(:buffer-1)
                                                      'word-authority '(:accounts ("A-1")))))
        (is (not (eq word seen)))
        (is (not (eq (word-payload word) (word-payload seen))))
        (is (not (eq (word-authority word) (word-authority seen))))))))
