;;;; test/test-datum-values.lisp — The kinds of value Datum accepts and refuses (VOX-D3, VOX-D22).
;;;;
;;;; Pure unit tests — no threads, no I/O. Each refusal is tested for its condition's class and
;;;; for the path to the offending element. The test of infinities names them through SBCL's
;;;; interface, and runs on SBCL only.

(in-package #:vox-tests)
(in-suite datum-values)

(defstruct test-point x y)

(defclass test-instance () ((slot :initform 1)))

;;; Acceptance

(def-test datum-accepts-its-kinds ()
  "Datum accepts integers, ratios, single and double floats, characters, strings, keywords, T,
NIL, symbols, symbol descriptors, proper lists, and general vectors, as trees."
  (let ((value (list 42 -7 (expt 2 100) 1/3 1.5f0 2.5d0 #\a #\U+1F600 "text" :key t nil
                     'vox-tests-registered:exported
                     (make-symbol-descriptor "SOMEWHERE" "ELSE")
                     (list 1 (list 2 3)) (vector 1 "two" (vector :three)))))
    (is (eq value (check-datum value)))))

#+sbcl
(def-test datum-accepts-special-floats ()
  "Negative zero and both infinities are Datum."
  (dolist (float (list -0.0f0 -0.0d0 sb-ext:single-float-positive-infinity
                       sb-ext:double-float-negative-infinity))
    (finishes (check-datum float))))

(def-test datum-accepts-a-list-sharing-a-later-cons ()
  "A list whose element is one of its own later tails is shared, not cyclic, and is accepted."
  (let* ((tail (list 3))
         (value (list* tail 2 tail)))
    (is (eq value (check-datum value)))))

;;; Refusals of kinds outside the profile

(def-test datum-refuses-kinds-outside-the-profile ()
  "Functions, streams, structures, instances, hash tables, packages, pathnames, and complex
numbers are refused as outside the profile, at the path of the offending element."
  (dolist (outsider (list #'car (make-string-output-stream) (make-test-point :x 1 :y 2)
                          (make-instance 'test-instance) (make-hash-table)
                          (find-package '#:cl) #p"/tmp/vox" #c(1 2)))
    ;; The offending value is compared with EQ apart: cl-hamcrest would take a function given
    ;; as an expected value for a matcher.
    (let ((condition (refusal (check-datum (list 0 (list 1 outsider))))))
      (assert-that condition
                   (instance-of 'datum-outside-profile (has-accessors 'datum-error-path '(1 1))))
      (is (eq outsider (datum-error-value condition))))))

(def-test datum-refuses-improper-lists ()
  "A dotted list is refused, at the path of the list."
  (dolist (improper (list (cons 1 2) (list* 1 2 3)))
    (assert-that (refusal (check-datum (vector :a improper)))
                 (instance-of 'datum-outside-profile
                              (has-accessors 'datum-error-path '(1))))))

(def-test datum-refuses-specialized-and-multidimensional-arrays ()
  "Arrays other than strings and general vectors are refused: specialized vectors, bit vectors,
and arrays of more than one dimension."
  (dolist (array (list (make-array 3 :element-type '(unsigned-byte 8))
                       (make-array 4 :element-type 'bit)
                       (make-array '(2 2) :initial-element 0)))
    (assert-that (refusal (check-datum (list array)))
                 (instance-of 'datum-outside-profile
                              (has-accessors 'datum-error-path '(0))))))

(def-test datum-refuses-uninterned-symbols ()
  "An uninterned symbol is refused, even where descriptors are accepted."
  (let ((symbol (make-symbol "LOOSE")))
    (assert-that (refusal (check-datum (list symbol)))
                 (instance-of 'datum-outside-profile (has-accessors 'datum-error-path '(0))))
    (assert-that (refusal (copy-datum symbol (make-test-registry) :unresolved :descriptor))
                 (instance-of 'datum-outside-profile))))

(def-test datum-refuses-characters-that-are-not-scalar-values ()
  "A surrogate is not a Unicode scalar value, and is refused alone, and in a string at the index
it holds."
  (let ((surrogate (code-char #xD800)))
    (assert-that (refusal (check-datum (list surrogate)))
                 (instance-of 'datum-outside-profile
                              (has-accessors 'datum-error-path '(0)
                                             'datum-error-value surrogate)))
    (assert-that (refusal (check-datum (list "ok" (concatenate 'string "ab" (string surrogate)))))
                 (instance-of 'datum-outside-profile
                              (has-accessors 'datum-error-path '(1 2))))))

(def-test datum-accepts-the-scalar-values-at-the-edges ()
  "The scalar values beside the surrogates, and the last code point, are accepted."
  (dolist (code '(#xD7FF #xE000 #x10FFFF))
    (finishes (check-datum (string (code-char code))))))

;;; Cycles

(def-test datum-refuses-a-cycle-through-a-cdr ()
  "A list whose tail returns to itself is refused as a cycle, never walked forever."
  (assert-that (refusal (check-datum (circular-list 1 2 3)))
               (instance-of 'datum-cycle (has-accessors 'datum-error-path '(3)))))

(def-test datum-refuses-a-cycle-through-a-car ()
  "A list that holds itself as an element is refused as a cycle."
  (let ((list (list 1 2)))
    (setf (second list) list)
    (assert-that (refusal (check-datum list))
                 (instance-of 'datum-cycle (has-accessors 'datum-error-path '(1))))))

(def-test datum-refuses-a-cycle-through-vectors-and-lists ()
  "A vector that holds itself, directly or through a list, is refused as a cycle."
  (let ((direct (make-array 1))
        (indirect (make-array 1)))
    (setf (aref direct 0) direct
          (aref indirect 0) (list :via indirect))
    (assert-that (refusal (check-datum direct))
                 (instance-of 'datum-cycle (has-accessors 'datum-error-path '(0))))
    (assert-that (refusal (check-datum indirect))
                 (instance-of 'datum-cycle (has-accessors 'datum-error-path '(0 1))))))

;;; Structure reached twice

(def-test datum-accepts-structure-reached-twice ()
  "A cons, string, or vector reached twice without a cycle is accepted."
  (let ((list (list 1 2))
        (string "shared")
        (vector (vector 3)))
    (finishes (check-datum (list list list string string vector vector)))))
