;;;; test/package.lisp — Test package for Vox.
;;;;
;;;; Square-conforming (see Spec.Square.md §5). Uses FiveAM for defining and running tests and
;;;; cl-hamcrest for structural assertions; the matchers come from the phantomics cl-hamcrest
;;;; fork (03b47a9 or later), not the Quicklisp release (Spec.Square.md §3).

(defpackage #:vox-tests
  (:use #:cl #:vox #:vox.effects)
  (:import-from #:fiveam
                #:def-suite #:in-suite #:def-test
                #:is #:is-true #:is-false #:signals #:finishes
                #:explain! #:results-status #:run)
  (:import-from #:hamcrest/fiveam
                #:assert-that)
  (:import-from #:hamcrest/matchers
                #:has-accessors #:has-type #:instance-of #:contains #:every-item
                #:has-plist-entries #:hasnt-plist-keys)
  ;; Internals the tests reach: the estimate of a value's encoded octets; the shape language's
  ;; checks; and the serving path, completions, and call contexts a carrier uses.
  (:import-from #:vox
                #:datum-octets
                #:check-shape #:match-shape #:shape-accepts-descriptors-p
                #:resolve-completion #:make-call-context #:next-word-id
                #:receive-payload #:serve-word #:seconds-until
                #:install-operation #:make-operation #:endpoint-workers)
  (:export #:run-all-tests #:run-suite))

;;; Packages whose symbols the tests of symbol resolution cross (VOX-D5). The first is
;;; registered by the tests' registries; it has a nickname, by which it must not be found, and
;;; an internal symbol, VOX-TESTS-REGISTERED::INTERNAL, interned when the tests are read. The
;;; second is never registered.

(defpackage #:vox-tests-registered
  (:use)
  (:nicknames #:vox-tests-reg)
  (:export #:exported))

(defpackage #:vox-tests-unregistered
  (:use)
  (:export #:other))
