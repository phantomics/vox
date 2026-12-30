;;;; test/test-operations.lisp — Endpoints, operation tables, and :describe (VOX-D6, VOX-D17,
;;;; VOX-D18, VOX-D20, VOX-D21).
;;;;
;;;; Pure unit tests — no threads, no I/O. Each test makes its own endpoints.

(in-package #:vox-tests)
(in-suite operations)

(def-test an-endpoint-is-named-by-a-keyword ()
  "An endpoint has a keyword for its name, a registry, and the Datum profile by default."
  (let ((endpoint (make-endpoint :name :prices)))
    (assert-that endpoint (instance-of 'endpoint (has-accessors 'endpoint-name :prices
                                                                'endpoint-profile *datum-profile*)))
    (is (typep (endpoint-registry endpoint) 'registry)))
  (signals type-error (make-endpoint :name "prices")))

(def-test define-operation-installs-an-operation-with-its-declarations ()
  "DEFINE-OPERATION installs an operation under its name, with its effect class, shapes,
required authority, and documentation; an operation that declares no effect class is
:effecting."
  (let ((endpoint (make-endpoint :name :prices)))
    (define-operation (endpoint :quote :effect :safe :payload '(:plist ((:symbol :type :string)))
                                       :result :rational :authority :trader
                                       :documentation "Quote a price.")
        (payload)
      (declare (ignore payload))
      1/4)
    (define-operation (endpoint :order) (payload) payload)
    (assert-that (find-operation endpoint :quote)
                 (instance-of 'operation
                              (has-accessors 'operation-name :quote
                                             'operation-effect :safe
                                             'operation-payload-shape
                                             '(:plist ((:symbol :type :string)))
                                             'operation-result-shape :rational
                                             'operation-authority :trader
                                             'operation-retention nil
                                             'operation-documentation "Quote a price.")))
    (is (eq :effecting (operation-effect (find-operation endpoint :order))))
    (is (null (find-operation endpoint :cancel)))))

(def-test declarations-are-checked-when-an-operation-is-defined ()
  "An unknown effect class, a malformed shape, and a required authority that is not Datum are
refused when the operation is defined, and nothing is installed."
  (let ((endpoint (make-endpoint :name :prices)))
    (signals error (define-operation (endpoint :a :effect :harmless) (p) p))
    (signals invalid-shape (define-operation (endpoint :b :payload '(:list)) (p) p))
    (signals invalid-shape (define-operation (endpoint :c :result :integr) (p) p))
    (signals error (define-operation (endpoint :d :authority (lambda ())) (p) p))
    (is (equal '(:describe) (mapcar #'operation-name (endpoint-operations endpoint))))))

(def-test duplicate-suppression-is-declared-by-effecting-operations ()
  "An effecting operation may suppress duplicates, for *IDENTIFIER-RETENTION* seconds when it
says T, or for the seconds it gives; a safe or idempotent one may not."
  (let ((endpoint (make-endpoint :name :ledger)))
    (define-operation (endpoint :post :suppress-duplicates t) (p) p)
    (define-operation (endpoint :pay :suppress-duplicates 60) (p) p)
    (is (= 1800 (operation-retention (find-operation endpoint :post))))
    (is (= 60 (operation-retention (find-operation endpoint :pay))))
    (signals error (define-operation (endpoint :peek :effect :safe :suppress-duplicates t)
                       (p) p))
    (signals error (define-operation (endpoint :zero :suppress-duplicates 0) (p) p))))

(def-test redefining-an-operation-replaces-it ()
  "Defining an operation again under its name replaces it, and REMOVE-OPERATION removes it."
  (let ((endpoint (make-endpoint :name :prices)))
    (define-operation (endpoint :quote :effect :safe) (p) (declare (ignore p)) 1)
    (define-operation (endpoint :quote :effect :idempotent) (p) (declare (ignore p)) 2)
    (is (eq :idempotent (operation-effect (find-operation endpoint :quote))))
    (is (= 1 (count :quote (endpoint-operations endpoint) :key #'operation-name)))
    (is-true (remove-operation endpoint :quote))
    (is-false (remove-operation endpoint :quote))
    (is (null (find-operation endpoint :quote)))))

(def-test describe-is-served-by-every-endpoint-and-reserved ()
  "Every endpoint serves :describe, a safe operation, from the start, and it may be neither
redefined nor removed."
  (let ((endpoint (make-endpoint :name :prices)))
    (is (eq :safe (operation-effect (find-operation endpoint :describe))))
    (signals error (define-operation (endpoint :describe) (p) p))
    (signals error (remove-operation endpoint :describe))))

(def-test describe-reports-every-operations-declarations ()
  ":describe returns the endpoint's name and, in order of name, each operation's name, effect
class, and whichever of its authority, shapes, retention, and documentation it declares; the
description matches the shape :describe declares for its result."
  (multiple-value-bind (server client) (make-test-endpoints)
    (define-operation (server :quote :effect :safe :payload '(:plist ((:symbol :type :string)))
                                     :authority :trader :documentation "Quote a price.")
        (p) p)
    (define-operation (server :order :suppress-duplicates t) (p) p)
    (multiple-value-bind (status description) (serve-now server (make-word :describe nil)
                                                         :client client)
      (is (eq :succeeded status))
      (is (eq :server (getf description :endpoint)))
      (is (equal '(:describe :order :quote)
                 (mapcar (lambda (entry) (getf entry :name)) (getf description :operations))))
      (is (equal '(:name :order :effect :effecting :suppress-duplicates 1800)
                 (second (getf description :operations))))
      (is (equal '(:name :quote :effect :safe :authority :trader
                   :payload (:plist ((:symbol :type :string)))
                   :documentation "Quote a price.")
                 (third (getf description :operations))))
      (finishes (match-shape description
                             (operation-result-shape (find-operation server :describe)))))))

(def-test word-identifiers-count-from-one-for-each-endpoint ()
  "Each endpoint numbers the words it submits from 1, independently of other endpoints."
  (multiple-value-bind (server client) (make-test-endpoints)
    (is (equal '(1 2 3) (list (next-word-id client) (next-word-id client) (next-word-id client))))
    (is (= 1 (next-word-id server)))))
