;;;; test/test-serving.lisp — Serving a word at an endpoint (VOX-D4, VOX-D5, VOX-D8, VOX-D9,
;;;; VOX-D17, VOX-D19, VOX-D20, VOX-D21).
;;;;
;;;; Pure unit tests — no threads, no I/O. Each test makes its own endpoints and serves words on
;;;; its own thread with SERVE-NOW, as a carrier will on its workers.

(in-package #:vox-tests)
(in-suite serving)

(defmacro define-quote (endpoint &rest options)
  "Define on ENDPOINT the operation :quote of the Plan's sketch, with OPTIONS added."
  `(define-operation (,endpoint :quote :effect :safe
                                       :payload '(:plist ((:symbol :type :string :required t)))
                                       :result '(:plist ((:symbol :type :string)
                                                         (:bid :type :rational)))
                                       ,@options)
       (payload)
     (list :symbol (getf payload :symbol) :bid 101/4)))

(defmacro with-ran-flag ((flag) &body body)
  "Bind FLAG to a cons whose car a handler sets to T when it runs."
  `(let ((,flag (list nil))) ,@body))

;;; The sketch, end to end

(def-test a-word-is-served-and-its-result-returned ()
  "A word naming :quote with a payload of its shape is served, and returns its result with the
status :succeeded and the operation's effect class, as the Plan's sketch has it."
  (multiple-value-bind (server client) (make-test-endpoints)
    (define-quote server)
    (multiple-value-bind (status result detail effect)
        (serve-now server (make-word :quote (list :symbol "ACME")) :client client)
      (is (eq :succeeded status))
      (is (equal '(:symbol "ACME" :bid 101/4) result))
      (is (null detail))
      (is (eq :safe effect)))))

(def-test the-payload-and-the-result-are-copies ()
  "The handler receives a copy of the payload, sharing no structure with the submitter's, and
the submitter receives a copy of the handler's result (VOX-D4)."
  (multiple-value-bind (server client) (make-test-endpoints)
    (let ((kept (list :symbol "ACME"))
          (seen nil))
      (define-operation (server :echo) (payload)
        (setf seen payload)
        kept)
      (let ((payload (list :symbol "ACME")))
        (multiple-value-bind (status result) (serve-now server (make-word :echo payload)
                                                        :client client)
          (is (eq :succeeded status))
          (is (equal payload seen))
          (is (not (eq payload seen)))
          (is (not (eq (second payload) (second seen))))
          (is (equal kept result))
          (is (not (eq kept result))))))))

;;; Refusals: the word did not run

(def-test an-unknown-operation-is-refused ()
  "A word naming an operation the serving endpoint lacks is refused with :unknown-operation, its
detail naming the operation and the word's identifier."
  (multiple-value-bind (server client) (make-test-endpoints)
    (let ((word (make-word :nothing nil)))
      (multiple-value-bind (status result detail effect) (serve-now server word :client client)
        (is (eq :refused status))
        (is (null result))
        (is (equal (list :code :unknown-operation :operation :nothing :word (word-id word))
                   detail))
        (is (null effect))))))

(def-test a-payload-outside-datum-is-refused ()
  "A payload outside Datum is refused with :invalid-payload, naming the path and reason, and the
handler does not run."
  (multiple-value-bind (server client) (make-test-endpoints)
    (with-ran-flag (ran)
      (define-operation (server :take) (payload) (setf (car ran) t) payload)
      (multiple-value-bind (status result detail)
          (serve-now server (make-word :take (list :f #'car)) :client client)
        (is (eq :refused status))
        (is (null result))
        (assert-that detail (has-plist-entries :code :invalid-payload :path '(1)
                                               :reason :outside-profile))
        (is-false (car ran)))
      (assert-that (nth-value 2 (serve-now server (make-word :take (circular-list 1))
                                           :client client))
                   (has-plist-entries :code :invalid-payload :reason :cycle)))))

(def-test a-payload-is-received-within-the-servers-profile ()
  "The payload is checked against the serving endpoint's profile, and a payload past a limit is
refused naming the limit."
  (let ((server (make-endpoint :name :server
                               :profile (tighten-profile *datum-profile* :max-length 2))))
    (define-operation (server :take) (payload) payload)
    (assert-that (nth-value 2 (serve-now server (make-word :take '(1 2 3))))
                 (has-plist-entries :code :invalid-payload :reason :limit :limit :length))))

(def-test a-payload-not-of-its-shape-is-refused ()
  "A payload not of its operation's shape is refused with :invalid-payload, naming the path, the
reason, and the type expected, and the handler does not run: a misspelt key is refused, not
passed to the handler as NIL."
  (multiple-value-bind (server client) (make-test-endpoints)
    (define-quote server)
    (multiple-value-bind (status result detail)
        (serve-now server (make-word :quote (list :symbl "ACME")) :client client)
      (is (eq :refused status))
      (is (null result))
      (assert-that detail (has-plist-entries :code :invalid-payload :operation :quote
                                             :path '(:symbl) :reason :unexpected)))
    (assert-that (nth-value 2 (serve-now server (make-word :quote (list :symbol 42))
                                         :client client))
                 (has-plist-entries :path '(:symbol) :reason :type :expected :string))))

(def-test an-unresolved-symbol-is-refused-unless-the-shape-accepts-descriptors ()
  "A symbol the serving endpoint's registry does not resolve is refused, failing closed, unless
the operation's shape names :descriptor; then it arrives as a descriptor where the shape allows
one, and is refused where it does not (VOX-D5, VOX-D21)."
  (multiple-value-bind (server client) (make-test-endpoints)
    (define-operation (server :strict) (payload) payload)
    (define-operation (server :lenient
                       :payload '(:plist ((:class :type (:or :symbol :descriptor))
                                          (:other :type :any))))
        (payload)
      (list :descriptor (symbol-descriptor-p (getf payload :class))))
    (assert-that (nth-value 2 (serve-now server
                                         (make-word :strict (list 'vox-tests-unregistered:other))
                                         :client client))
                 (has-plist-entries :code :invalid-payload :path '(0) :reason :unresolved-symbol))
    (multiple-value-bind (status result)
        (serve-now server (make-word :lenient (list :class 'vox-tests-unregistered:other))
                   :client client)
      (is (eq :succeeded status))
      (is (equal '(:descriptor t) result)))
    (assert-that (nth-value 2 (serve-now server
                                         (make-word :lenient
                                                    (list :other 'vox-tests-unregistered:other))
                                         :client client))
                 (has-plist-entries :code :invalid-payload :path '(:other) :reason :type))))

(def-test a-word-past-its-deadline-is-refused ()
  "A word whose deadline has passed before it starts is refused with :deadline-exceeded, and the
handler does not run (VOX-D19)."
  (multiple-value-bind (server client) (make-test-endpoints)
    (with-ran-flag (ran)
      (define-operation (server :slow) (payload) (setf (car ran) t) payload)
      (multiple-value-bind (status result detail)
          (serve-now server (make-word :slow nil) :client client :deadline (deadline-after 0))
        (is (eq :refused status))
        (is (null result))
        (assert-that detail (has-plist-entries :code :deadline-exceeded))
        (is-false (car ran))))))

;;; Authorization (VOX-D20)

(defclass test-closed-endpoint (endpoint) ()
  (:documentation "An endpoint that serves only :describe, and only to the endpoint :client."))

(defmethod authorize ((endpoint test-closed-endpoint) context operation)
  (and (eq (operation-name operation) :describe)
       (eq :client (endpoint-name (call-context-submitter context)))))

(defclass test-faulty-endpoint (endpoint) ()
  (:documentation "An endpoint whose authorization signals an error."))

(defmethod authorize ((endpoint test-faulty-endpoint) context operation)
  (declare (ignore context operation))
  (error "The authorization service is down."))

(def-test an-operation-requiring-authority-refuses-a-word-without-it ()
  "An operation that requires an authority token refuses, with :unauthorized and before its shape
is checked, a word that presents none or another; it runs for a word that presents the token or
a list holding it."
  (multiple-value-bind (server client) (make-test-endpoints)
    (define-quote server :authority :trader)
    (dolist (authority '(nil :viewer (:viewer :auditor)))
      (assert-that (nth-value 2 (serve-now server (make-word :quote (list :symbl "ACME"))
                                           :client client :authority authority))
                   (has-plist-entries :code :unauthorized)))
    (dolist (authority '(:trader (:viewer :trader)))
      (is (eq :succeeded (serve-now server (make-word :quote (list :symbol "ACME"))
                                    :client client :authority authority))))))

(def-test authorization-is-a-generic-function-an-endpoint-may-specialize ()
  "An endpoint of its own class may decide authorization for itself, from the call context and
the operation."
  (let ((server (make-instance 'test-closed-endpoint :name :server :registry (make-registry)
                                                     :profile *datum-profile*)))
    (define-operation (server :open) (payload) payload)
    (is (eq :succeeded (serve-now server (make-word :describe nil))))
    (assert-that (nth-value 2 (serve-now server (make-word :open nil)))
                 (has-plist-entries :code :unauthorized))))

(def-test an-error-in-authorization-refuses-the-word-as-internal ()
  "An error signalled while authorizing a word refuses it with :internal: it did not run."
  (let ((server (make-instance 'test-faulty-endpoint :name :server :registry (make-registry)
                                                     :profile *datum-profile*)))
    (define-operation (server :open) (payload) payload)
    (multiple-value-bind (status result detail) (serve-now server (make-word :open nil))
      (is (eq :refused status))
      (is (null result))
      (assert-that detail (has-plist-entries :code :internal)))))

(def-test the-handler-reads-its-call-context ()
  "While its handler runs, a word's call context gives the submitting endpoint, the authority,
and the deadline; outside, there is none."
  (multiple-value-bind (server client) (make-test-endpoints)
    (let ((deadline (deadline-after 30))
          (seen nil))
      (define-operation (server :who) (payload)
        (declare (ignore payload))
        (setf seen (vox-context))
        nil)
      (serve-now server (make-word :who nil) :client client :authority '(:a 1)
                                             :deadline deadline)
      (assert-that seen (instance-of 'call-context
                                     (has-accessors 'call-context-submitter client
                                                    'call-context-authority '(:a 1)
                                                    'call-context-deadline deadline)))
      (is (null (vox-context))))))

;;; Failures: the word ran (VOX-D8)

(def-test a-handlers-error-fails-the-word-with-public-detail-only ()
  "An error a handler signals ends the word :failed with the code :handler-error; by default its
detail is the code, the operation, and the word's identifier, and nothing of the condition, which
the serving endpoint keeps."
  (multiple-value-bind (server client) (make-test-endpoints)
    (define-operation (server :broken :effect :idempotent) (payload)
      (declare (ignore payload))
      (error "Secret path /srv/prices/db is unreachable."))
    (let ((word (make-word :broken nil)))
      (multiple-value-bind (status result detail effect) (serve-now server word :client client)
        (is (eq :failed status))
        (is (null result))
        (is (equal (list :code :handler-error :operation :broken :word (word-id word)) detail))
        (is (eq :idempotent effect)))
      (assert-that (first (endpoint-failures server))
                   (has-plist-entries :word (word-id word) :operation :broken
                                      :code :handler-error))
      (is (typep (getf (first (endpoint-failures server)) :condition) 'simple-error)))))

(def-test an-endpoint-keeps-only-its-latest-failures ()
  "An endpoint keeps *FAILURES-KEPT* failures, the latest first."
  (let ((server (make-endpoint :name :server))
        (client (make-endpoint :name :client))
        (*failures-kept* 3))
    (define-operation (server :broken) (payload) (error "Failure ~d." payload))
    (dotimes (i 5)
      (serve-now server (make-word :broken i) :client client))
    (is (= 3 (length (endpoint-failures server))))
    (is (equal '(5 4 3) (mapcar (lambda (entry) (getf entry :word))
                                (endpoint-failures server))))))

(defclass test-disclosing-endpoint (endpoint) ()
  (:documentation "An endpoint that discloses the conditions of its failures."))

(defmethod disclose-failure ((endpoint test-disclosing-endpoint) condition)
  (declare (ignore condition))
  t)

(define-condition test-unprintable-error (error) ()
  (:report (lambda (condition stream)
             (declare (ignore condition stream))
             (error "The report itself fails."))))

(defun make-disclosing-server ()
  (make-instance 'test-disclosing-endpoint :name :server :registry (make-registry)
                                           :profile *datum-profile*))

(def-test an-endpoint-that-discloses-adds-the-condition-and-message ()
  "An endpoint whose DISCLOSE-FAILURE is true adds the condition's class name and its printed
message to a failure's detail."
  (let ((server (make-disclosing-server)))
    (define-operation (server :broken) (payload)
      (declare (ignore payload))
      (error "Price feed down."))
    (assert-that (nth-value 2 (serve-now server (make-word :broken nil)))
                 (has-plist-entries :code :handler-error
                                    :condition "COMMON-LISP:SIMPLE-ERROR"
                                    :message "Price feed down."))))

(def-test a-disclosed-message-is-bounded-and-safe-to-print ()
  "A disclosed message is cut to *DISCLOSED-MESSAGE-LENGTH* characters, and one whose report
signals an error is replaced by the condition's class name."
  (let ((server (make-disclosing-server))
        (*disclosed-message-length* 10))
    (define-operation (server :long) (payload)
      (declare (ignore payload))
      (error "~a" (make-string 100 :initial-element #\x)))
    (define-operation (server :unprintable) (payload)
      (declare (ignore payload))
      (error 'test-unprintable-error))
    (is (= 10 (length (getf (nth-value 2 (serve-now server (make-word :long nil))) :message))))
    (is (search "TEST-UNPRINTABLE-ERROR"
                (getf (nth-value 2 (serve-now server (make-word :unprintable nil))) :message)))))

(def-test a-result-outside-datum-or-its-shape-fails-the-word ()
  "A result outside Datum, one holding a symbol the submitter's registry does not resolve, and
one not of the operation's result shape each end the word :failed with :handler-error, whose
default detail does not include the path of the mismatch."
  (multiple-value-bind (server client) (make-test-endpoints)
    (define-operation (server :closure) (payload) (declare (ignore payload)) (list #'car))
    (define-operation (server :foreign) (payload)
      (declare (ignore payload))
      'vox-tests-unregistered:other)
    (define-operation (server :misshapen :result '(:plist ((:bid :type :rational)))) (payload)
      (declare (ignore payload))
      (list :bid "high"))
    (dolist (operation '(:closure :foreign :misshapen))
      (multiple-value-bind (status result detail) (serve-now server (make-word operation nil)
                                                             :client client)
        (is (eq :failed status))
        (is (null result))
        (assert-that detail (has-plist-entries :code :handler-error :operation operation))
        (assert-that detail (hasnt-plist-keys :path :condition :message))))))

(define-condition test-storage-exhausted (storage-condition) ()
  (:documentation "A storage condition a handler signals, as exhausted storage would be."))

(def-test a-condition-that-is-not-an-error-passes-through ()
  "A condition a handler signals that is not an error, such as exhausted storage, is not turned
into a failure: it passes through serving, to end the worker (VOX-D9)."
  (let ((server (make-endpoint :name :server)))
    (define-operation (server :hungry) (payload)
      (declare (ignore payload))
      (error 'test-storage-exhausted))
    (signals storage-condition (serve-now server (make-word :hungry nil)))))
