;;;; vox.asd

(asdf:defsystem #:vox
  :description "Vox (Votive Object eXchange): declarative work and data exchange between Lisp images."
  :author "Andrew Sengul"
  :license "BSD"
  :version "0.0.1"
  :serial t
  :depends-on (#:bordeaux-threads #:lparallel)
  :pathname "src/"
  :in-order-to ((asdf:test-op (asdf:test-op #:vox/test)))
  :components ((:file "package")
               (:file "conditions")
               (:file "datum")
               (:file "shape")
               (:file "protocol")
               (:file "endpoint")
               (:file "carrier")
               (:file "in-image")
               (:file "faults")))

(asdf:defsystem #:vox/examples
  :description "Worked examples of Vox's use: the effects executor of VOX-D16."
  :author "Andrew Sengul"
  :license "BSD"
  :version "0.0.1"
  :serial t
  :depends-on (#:vox)
  :pathname "src/examples/"
  :components ((:file "effects")))

(asdf:defsystem #:vox/test
  :description "Test suite for Vox (FiveAM and cl-hamcrest)."
  :author "Andrew Sengul"
  :license "BSD"
  :version "0.0.1"
  :serial t
  :depends-on (#:vox #:vox/examples #:fiveam #:hamcrest/fiveam)
  :pathname "test/"
  :components ((:file "package")
               (:file "helpers")
               (:file "test-systems")
               (:file "test-datum-values")
               (:file "test-datum-copying")
               (:file "test-datum-symbols")
               (:file "test-datum-limits")
               (:file "test-datum-equality")
               (:file "test-shapes")
               (:file "test-words")
               (:file "test-operations")
               (:file "test-serving")
               (:file "test-submitting")
               (:file "test-admission")
               (:file "test-chains")
               (:file "test-cancellation")
               (:file "test-nesting")
               (:file "test-workers")
               (:file "test-authorization")
               (:file "test-duplicates")
               (:file "test-faults")
               (:file "test-in-image")
               (:file "test-effects"))
  :perform (asdf:test-op (o s)
             (uiop:symbol-call '#:vox-tests '#:run-all-tests)))
