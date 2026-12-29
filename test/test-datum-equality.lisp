;;;; test/test-datum-equality.lisp — Equality of Datum values as the format defines it (VOX-D22).
;;;;
;;;; Pure unit tests — no threads, no I/O. The tests of NaNs make floats from their bits through
;;;; SBCL's interface, and run on SBCL only.

(in-package #:vox-tests)
(in-suite datum-equality)

(def-test numbers-are-equal-only-within-their-kind ()
  "Integers and ratios are equal when numerically equal; an integer is never equal to a float,
nor a single float to a double."
  (is-true (datum-equal (expt 2 100) (expt 2 100)))
  (is-true (datum-equal 2/4 1/2))
  (is-false (datum-equal 3 3.0f0))
  (is-false (datum-equal 1.5f0 1.5d0))
  (is-false (datum-equal 1/2 0.5d0)))

(def-test floats-are-equal-by-their-bits ()
  "Floats of one format are equal when their bits are, so negative zero is not zero."
  (is-true (datum-equal 2.5d0 2.5d0))
  (is-false (datum-equal 0.0f0 -0.0f0))
  (is-false (datum-equal 0.0d0 -0.0d0)))

#+sbcl
(def-test every-nan-of-a-format-is-one-value ()
  "NaNs are equal within a format whatever their payloads, since a NaN is made canonical, and
are not equal across formats or to any other float."
  (let ((quiet (sb-kernel:make-single-float #x7FC00000))
        (payload (sb-kernel:make-single-float #x7FC00123))
        (double (sb-kernel:make-double-float #x7FF80000 0)))
    (is-true (datum-equal quiet payload))
    (is-false (datum-equal quiet double))
    (is-false (datum-equal quiet 0.0f0))))

(def-test characters-and-strings-are-equal-by-code-point ()
  "Characters are equal when their code points are, and strings when their characters are,
whatever the strings' element types; a string is not a vector of characters."
  (is-true (datum-equal #\a #\a))
  (is-false (datum-equal #\a #\A))
  (is-true (datum-equal "abc" (coerce "abc" 'base-string)))
  (is-false (datum-equal "abc" "abd"))
  (is-false (datum-equal "abc" (vector #\a #\b #\c))))

(def-test a-symbol-and-its-descriptor-are-one-value ()
  "Symbols are equal when the names of their packages and of themselves are, so a symbol equals
its descriptor, a keyword the descriptor naming it among the keywords, and NIL the descriptor of
COMMON-LISP's NIL."
  (is-true (datum-equal 'vox-tests-registered:exported
                        (make-symbol-descriptor "VOX-TESTS-REGISTERED" "EXPORTED")))
  (is-true (datum-equal (make-symbol-descriptor "KEYWORD" "KEY") :key))
  (is-true (datum-equal nil (make-symbol-descriptor "COMMON-LISP" "NIL")))
  (is-false (datum-equal :key 'vox-tests-unregistered:other))
  (is-false (datum-equal (make-symbol-descriptor "A" "X") (make-symbol-descriptor "B" "X"))))

(def-test lists-and-vectors-are-equal-element-by-element ()
  "Lists, and vectors, are equal when of one length with equal elements in order; a list is not
a vector."
  (is-true (datum-equal (list 1 "a" (vector 2.0d0)) (list 1 "a" (vector 2.0d0))))
  (is-false (datum-equal (list 1 2) (list 1 2 3)))
  (is-false (datum-equal (list 1 2) (list 2 1)))
  (is-false (datum-equal (list 1 2) (vector 1 2)))
  (is-false (datum-equal (list 3) (list 3.0f0))))

(def-test a-copy-is-equal-to-its-original ()
  "Every value copy-datum accepts is equal to its copy."
  (let ((registry (make-test-registry)))
    (dolist (value (list 0 -1 (expt 7 300) -5/3 1.0f0 -0.0d0 #\U+10FFFF "" "text"
                         :key t nil 'vox-tests-registered:exported
                         (list) (vector) (list 1 (vector "two" (list :three)))))
      (is-true (datum-equal value (copy-datum value registry)) "~s differs from its copy" value))))
