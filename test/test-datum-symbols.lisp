;;;; test/test-datum-symbols.lisp — Symbols and descriptors crossing a registry (VOX-D5, VOX-D22).
;;;;
;;;; Pure unit tests — no threads, no I/O. Each test makes its own registry; the packages they
;;;; cross, VOX-TESTS-REGISTERED and VOX-TESTS-UNREGISTERED, are defined with the test package and
;;;; never changed, and no test interns a symbol.

(in-package #:vox-tests)
(in-suite datum-symbols)

(def-test t-nil-and-keywords-always-resolve ()
  "T, NIL, and keywords resolve under a registry with no packages in it."
  (let ((registry (make-registry)))
    (is (equal '(t nil :key) (copy-datum '(t nil :key) registry)))))

(def-test an-external-symbol-of-a-registered-package-crosses-as-itself ()
  "An external symbol of a registered package resolves to itself."
  (is (eq 'vox-tests-registered:exported
          (copy-datum 'vox-tests-registered:exported (make-test-registry)))))

(def-test unresolved-symbols-are-refused-by-default ()
  "An internal symbol of a registered package, a symbol of an unregistered package, and a
symbol of COMMON-LISP other than T and NIL do not resolve, and are refused, failing closed."
  (let ((registry (make-test-registry)))
    (dolist (symbol (list 'vox-tests-registered::internal 'vox-tests-unregistered:other 'car))
      (assert-that (refusal (copy-datum (list 0 symbol) registry))
                   (instance-of 'datum-unresolved-symbol
                                (has-accessors
                                 'datum-error-path '(1)
                                 'datum-error-package-name (package-name (symbol-package symbol))
                                 'datum-error-symbol-name (symbol-name symbol)))))))

(def-test unresolved-symbols-become-descriptors-where-accepted ()
  "Where descriptors are accepted, a symbol that does not resolve crosses as a descriptor of its
package's name and its own."
  (let ((copy (copy-datum 'vox-tests-registered::internal (make-test-registry)
                          :unresolved :descriptor)))
    (assert-that copy
                 (instance-of 'symbol-descriptor
                              (has-accessors 'symbol-descriptor-package "VOX-TESTS-REGISTERED"
                                             'symbol-descriptor-name "INTERNAL")))))

(def-test a-descriptor-crosses-as-the-symbol-it-names-where-that-resolves ()
  "A descriptor and its symbol are one value, so a descriptor of an external symbol of a
registered package crosses as the symbol."
  (is (eq 'vox-tests-registered:exported
          (copy-datum (make-symbol-descriptor "VOX-TESTS-REGISTERED" "EXPORTED")
                      (make-test-registry)))))

(def-test a-descriptor-that-does-not-resolve-stays-a-fresh-descriptor ()
  "A descriptor that does not resolve crosses, where descriptors are accepted, as a fresh
descriptor of the same names, and is refused where they are not."
  (let* ((registry (make-test-registry))
         (descriptor (make-symbol-descriptor "NOWHERE" "NOTHING"))
         (copy (copy-datum descriptor registry :unresolved :descriptor)))
    (is (not (eq descriptor copy)))
    (is (datum-equal descriptor copy))
    (assert-that (refusal (copy-datum descriptor registry))
                 (instance-of 'datum-unresolved-symbol))))

(def-test crossing-never-interns ()
  "A descriptor naming a symbol that does not exist, in a registered package or among the
keywords, does not resolve, and crossing it creates no symbol."
  (let ((registry (make-test-registry)))
    (copy-datum (list (make-symbol-descriptor "VOX-TESTS-REGISTERED" "NEVER-MADE")
                      (make-symbol-descriptor "KEYWORD" "VOX-TESTS-NEVER-MADE"))
                registry :unresolved :descriptor)
    (is-false (nth-value 1 (find-symbol "NEVER-MADE" '#:vox-tests-registered)))
    (is-false (nth-value 1 (find-symbol "VOX-TESTS-NEVER-MADE" '#:keyword)))))

(def-test packages-are-named-by-their-names-never-their-nicknames ()
  "A descriptor naming a registered package by its nickname does not resolve, and registering a
package by its nickname registers its name."
  (let ((registry (make-registry '#:vox-tests-reg)))
    (is (equal '("VOX-TESTS-REGISTERED") (registered-packages registry)))
    (assert-that (refusal (copy-datum (make-symbol-descriptor "VOX-TESTS-REG" "EXPORTED")
                                      registry))
                 (instance-of 'datum-unresolved-symbol))))

(def-test unregistering-a-package-stops-its-symbols-resolving ()
  "Once its package is unregistered, an external symbol no longer resolves."
  (let ((registry (make-test-registry)))
    (is-true (unregister-package registry '#:vox-tests-registered))
    (assert-that (refusal (copy-datum 'vox-tests-registered:exported registry))
                 (instance-of 'datum-unresolved-symbol))))

(def-test check-without-a-registry-accepts-any-interned-symbol ()
  "Without a registry, CHECK-DATUM resolves nothing and accepts any interned symbol; with one,
it refuses a symbol that does not resolve."
  (let ((value (list 'car 'vox-tests-unregistered:other)))
    (is (eq value (check-datum value)))
    (assert-that (refusal (check-datum value :registry (make-test-registry)))
                 (instance-of 'datum-unresolved-symbol (has-accessors 'datum-error-path '(0))))))

(def-test a-descriptor-must-name-scalar-values ()
  "A descriptor whose names hold a character that is not a Unicode scalar value is refused."
  (let ((descriptor (make-symbol-descriptor (string (code-char #xDFFF)) "NAME")))
    (assert-that (refusal (check-datum (list descriptor)))
                 (instance-of 'datum-outside-profile (has-accessors 'datum-error-path '(0))))))
