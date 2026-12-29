;;;; test/test-datum-copying.lisp — Copies made by copy-datum (VOX-D3, VOX-D4, VOX-D13).
;;;;
;;;; Pure unit tests — no threads, no I/O. The tests of NaNs and infinities make floats from
;;;; their bits or name them through SBCL's interface, and run on SBCL only.

(in-package #:vox-tests)
(in-suite datum-copying)

(defun shares-structure-p (a b)
  "True if the trees A and B share any cons, string, or vector."
  (let ((seen (make-hash-table :test 'eq)))
    (labels ((note (x)
               (typecase x
                 (cons (setf (gethash x seen) t) (note (car x)) (note (cdr x)))
                 (string (setf (gethash x seen) t))
                 (vector (setf (gethash x seen) t) (map nil #'note x))))
             (shared (x)
               (typecase x
                 (cons (or (gethash x seen) (shared (car x)) (shared (cdr x))))
                 (string (gethash x seen))
                 (vector (or (gethash x seen) (some #'shared x))))))
      (note a)
      (shared b))))

(def-test copy-shares-no-structure ()
  "A copy is equal to its original and shares no cons, string, or vector with it."
  (let* ((original (list 1 "two" (vector 3 (list 4 "five")) (list (list 6))))
         (copy (copy-datum original (make-test-registry))))
    (is (datum-equal original copy))
    (is-false (shares-structure-p original copy))))

(def-test copy-returns-atoms-themselves ()
  "Numbers, characters, and symbols that resolve are immutable, and are returned as they are."
  (let ((registry (make-test-registry)))
    (dolist (atom (list 7 (expt 3 90) 2/3 1.25f0 -0.0d0 #\x :key t 'vox-tests-registered:exported))
      (is (eql atom (copy-datum atom registry))))))

(def-test copy-makes-structure-reached-twice-two-copies ()
  "A cons, string, or vector reached twice is copied apart: each occurrence has its own copy."
  (let* ((list (list 1 2))
         (string "shared")
         (vector (vector 3))
         (copy (copy-datum (list list list string string vector vector) (make-test-registry))))
    (is (not (eq (first copy) (second copy))))
    (is (not (eq (third copy) (fourth copy))))
    (is (not (eq (fifth copy) (sixth copy))))
    (is (datum-equal (first copy) (second copy)))))

(def-test copy-makes-strings-simple-strings-of-characters ()
  "A base string, or a string with a fill pointer, is copied as a simple string of characters
holding its active elements."
  (let ((registry (make-test-registry))
        (filled (make-array 5 :element-type 'character :fill-pointer 3
                              :initial-contents "abcde")))
    (assert-that (copy-datum (coerce "base" 'base-string) registry)
                 (has-type '(simple-array character (4))))
    (let ((copy (copy-datum filled registry)))
      (assert-that copy (has-type '(simple-array character (3))))
      (is (string= "abc" copy)))))

(def-test copy-makes-general-vectors-simple-vectors ()
  "An adjustable vector with a fill pointer, or a displaced one, is copied as a simple vector of
its active elements."
  (let* ((registry (make-test-registry))
         (adjustable (make-array 4 :adjustable t :fill-pointer 2 :initial-contents '(1 2 3 4)))
         (base (vector 0 1 2 3 4))
         (displaced (make-array 2 :displaced-to base :displaced-index-offset 2)))
    (let ((copy (copy-datum adjustable registry)))
      (assert-that copy (has-type 'simple-vector))
      (is (equalp #(1 2) copy)))
    (let ((copy (copy-datum displaced registry)))
      (assert-that copy (has-type 'simple-vector))
      (is (equalp #(2 3) copy)))))

(def-test check-datum-returns-the-value-itself ()
  "CHECK-DATUM copies nothing: it returns the value it was given."
  (let ((value (list "a" (vector 1))))
    (is (eq value (check-datum value)))))

(def-test copy-requires-a-registry ()
  "A copy crosses to a receiver, so COPY-DATUM requires the receiver's registry."
  (signals type-error (copy-datum 1 nil)))

(def-test copy-refuses-an-unknown-policy-for-unresolved-symbols ()
  "UNRESOLVED is :REFUSE or :DESCRIPTOR, and nothing else."
  (signals error (copy-datum 1 (make-test-registry) :unresolved :intern)))

#+sbcl
(def-test copy-writes-every-nan-as-the-canonical-quiet-nan ()
  "A NaN of any payload, quiet or signalling, is copied as the one quiet NaN of its format, as
the codec writes it."
  (let ((registry (make-test-registry)))
    (dolist (bits '(#x7FC00001 #x7F800001 #x-00400000))
      (let ((copy (copy-datum (sb-kernel:make-single-float bits) registry)))
        (assert-that copy (has-type 'single-float))
        (is (= #x7FC00000 (sb-kernel:single-float-bits copy)))))
    (dolist (high '(#x7FF80000 #x7FF00000 #x-00080000))
      (let ((copy (copy-datum (sb-kernel:make-double-float high 1) registry)))
        (assert-that copy (has-type 'double-float))
        (is (= #x7FF80000 (sb-kernel:double-float-high-bits copy)))
        (is (= 0 (sb-kernel:double-float-low-bits copy)))))))

#+sbcl
(def-test copy-keeps-negative-zero-and-infinities ()
  "Negative zero and the infinities are copied as themselves."
  (let ((registry (make-test-registry)))
    (dolist (float (list -0.0f0 -0.0d0 sb-ext:single-float-negative-infinity
                         sb-ext:double-float-positive-infinity))
      (is (eql float (copy-datum float registry))))))
