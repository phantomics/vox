;;;; conditions.lisp

(in-package #:vox)

(defun describe-offender (value)
  "A short description of an offending VALUE, printed without walking it, since it may be large
or circular."
  (typecase value
    (character (format nil "the character U+~4,'0X" (char-code value)))
    (symbol (if (symbol-package value)
                (let ((*package* (find-package '#:keyword)))
                  (format nil "the symbol ~s" value))
                (format nil "the uninterned symbol ~a" (symbol-name value))))
    (t (format nil "a value of type ~s" (type-of value)))))

(define-condition datum-error (error)
  ((path :initarg :path :initform nil :reader datum-error-path
         :documentation "The indices leading from the root of the value to the offending element.")
   (value :initarg :value :initform nil :reader datum-error-value
          :documentation "The offending element."))
  (:documentation "A value was refused by a payload profile (VOX-D3). Each subclass names a cause.")
  (:report (lambda (condition stream)
             (format stream "Datum refuses ~a at path ~s."
                     (describe-offender (datum-error-value condition))
                     (datum-error-path condition)))))

(define-condition datum-outside-profile (datum-error) ()
  (:documentation "The value is not among the kinds the profile accepts."))

(define-condition datum-cycle (datum-error) ()
  (:documentation "The value contains itself.")
  (:report (lambda (condition stream)
             (format stream "Datum refuses a cycle: ~a at path ~s is reached again within itself."
                     (describe-offender (datum-error-value condition))
                     (datum-error-path condition)))))

(define-condition datum-limit-exceeded (datum-error)
  ((limit :initarg :limit :reader datum-error-limit
          :documentation "The kind of limit exceeded: :depth, :length, :string-length, :values,
:integer-bits, or :octets.")
   (maximum :initarg :maximum :reader datum-error-maximum
            :documentation "The limit's value in the profile that was applied."))
  (:documentation "The value exceeds one of the profile's limits (VOX-D11).")
  (:report (lambda (condition stream)
             (format stream "Datum's limit of ~d ~a is exceeded at path ~s."
                     (datum-error-maximum condition)
                     (ecase (datum-error-limit condition)
                       (:depth "for depth")
                       (:length "elements in a list or vector")
                       (:string-length "characters in a string")
                       (:values "values in all")
                       (:integer-bits "bits in an integer")
                       (:octets "octets in all"))
                     (datum-error-path condition)))))

(define-condition datum-unresolved-symbol (datum-error)
  ((named-package :initarg :package-name :reader datum-error-package-name)
   (named-symbol :initarg :symbol-name :reader datum-error-symbol-name))
  (:documentation "A symbol, or a symbol descriptor, does not resolve in the receiver's registry,
and descriptors were not accepted in its place (VOX-D5).")
  (:report (lambda (condition stream)
             (format stream "The symbol named ~s in the package named ~s, at path ~s, does not ~
                             resolve in the receiver's registry."
                     (datum-error-symbol-name condition)
                     (datum-error-package-name condition)
                     (datum-error-path condition)))))

(define-condition invalid-shape (error)
  ((shape :initarg :shape :reader invalid-shape-shape
          :documentation "The shape, or the part of it, that is not well formed.")
   (reason :initarg :reason :reader invalid-shape-reason
           :documentation "A sentence saying what is wrong with it."))
  (:documentation "A payload or result shape given to DEFINE-OPERATION is not well formed (VOX-D21).
It is signalled when the operation is defined, not when a word first arrives.")
  (:report (lambda (condition stream)
             (let ((*print-circle* t) (*print-length* 8) (*print-level* 4))
               (format stream "The shape ~s is not well formed: ~a"
                       (invalid-shape-shape condition) (invalid-shape-reason condition))))))

(define-condition shape-mismatch (error)
  ((path :initarg :path :initform nil :reader shape-mismatch-path
         :documentation "The keys and indices leading from the root of the value to the mismatch.")
   (reason :initarg :reason :reader shape-mismatch-reason
           :documentation "The kind of mismatch: :type, :missing, :unexpected, or :malformed.")
   (expected :initarg :expected :initform nil :reader shape-mismatch-expected
             :documentation "A summary of the type expected where the mismatch was found.")
   (value :initarg :value :initform nil :reader shape-mismatch-value
          :documentation "The value found there, or NIL if a required key was missing."))
  (:documentation "A payload or result does not match its operation's declared shape (VOX-D21).")
  (:report (lambda (condition stream)
             (format stream "~a at path ~s does not match the shape~@[, which expects ~s~]: ~a."
                     (if (eq (shape-mismatch-reason condition) :missing)
                         "A required key"
                         (describe-offender (shape-mismatch-value condition)))
                     (shape-mismatch-path condition)
                     (shape-mismatch-expected condition)
                     (ecase (shape-mismatch-reason condition)
                       (:type "the value is not of the type")
                       (:missing "the key is absent")
                       (:unexpected "the key is not named by a closed shape")
                       (:malformed "it is not a plist of distinct keywords"))))))
