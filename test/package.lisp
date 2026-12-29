;;;; test/package.lisp — Test package for Vox.
;;;;
;;;; Square-conforming (see Spec.Square.md §5). Uses FiveAM for defining and running tests and
;;;; cl-hamcrest for structural assertions; the matchers come from the phantomics cl-hamcrest
;;;; fork (03b47a9 or later), not the Quicklisp release (Spec.Square.md §3).

(defpackage #:vox-tests
  (:use #:cl #:vox)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test
                #:is #:is-true #:is-false #:signals #:finishes
                #:explain! #:results-status #:run)
  (:import-from #:hamcrest/fiveam
                #:assert-that)
  (:export #:run-all-tests #:run-suite))
