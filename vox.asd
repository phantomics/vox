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
  :components ((:file "package")))

(asdf:defsystem #:vox/test
  :description "Test suite for Vox (FiveAM and cl-hamcrest)."
  :author "Andrew Sengul"
  :license "BSD"
  :version "0.0.1"
  :serial t
  :depends-on (#:vox #:fiveam #:hamcrest/fiveam)
  :pathname "test/"
  :components ((:file "package")
               (:file "helpers")
               (:file "test-systems"))
  :perform (asdf:test-op (o s)
             (uiop:symbol-call '#:vox-tests '#:run-all-tests)))
