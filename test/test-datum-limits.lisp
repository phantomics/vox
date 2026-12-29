;;;; test/test-datum-limits.lisp — The Datum profile's limits (VOX-D11) and the estimate of octets.
;;;;
;;;; Pure unit tests — no threads, no I/O. The tests at the default limits build values of up to
;;;; a million characters, which takes milliseconds; the others tighten the profile.

(in-package #:vox-tests)
(in-suite datum-limits)

(defun limit-refusal (value limit &rest tightened)
  "The refusal of VALUE under the Datum profile with the limits TIGHTENED, if it names LIMIT."
  (let ((condition (refusal (check-datum value :profile (apply #'tighten-profile *datum-profile*
                                                               tightened)))))
    (and (typep condition 'datum-limit-exceeded)
         (eq limit (datum-error-limit condition))
         condition)))

(def-test the-datum-profile-has-the-default-limits ()
  "The Datum profile's limits are VOX-D11's defaults."
  (assert-that *datum-profile*
               (instance-of 'profile
                            (has-accessors 'profile-name :datum
                                           'profile-max-depth 64
                                           'profile-max-length 65536
                                           'profile-max-string-length 1048576
                                           'profile-max-values 1048576
                                           'profile-max-integer-bits 4096
                                           'profile-max-octets 16777216))))

(def-test a-profile-may-be-tightened-but-not-loosened ()
  "Tightening lowers the limits given and keeps the others and the profile's name; a limit
raised, or not a positive integer, is an error."
  (assert-that (tighten-profile *datum-profile* :max-depth 8 :max-octets 1024)
               (has-accessors 'profile-name :datum
                              'profile-max-depth 8
                              'profile-max-octets 1024
                              'profile-max-length 65536))
  (signals error (tighten-profile *datum-profile* :max-depth 65))
  (signals error (tighten-profile *datum-profile* :max-values 0)))

(def-test depth-is-limited ()
  "Sixty-four lists or vectors may enclose one another; a sixty-fifth is refused, at its path."
  (finishes (check-datum (nested-lists 64)))
  (assert-that (refusal (check-datum (nested-lists 65)))
               (instance-of 'datum-limit-exceeded
                            (has-accessors 'datum-error-limit :depth
                                           'datum-error-maximum 64
                                           'datum-error-path (make-list 64 :initial-element 0))))
  (is-true (limit-refusal (vector (vector (vector))) :depth :max-depth 2)))

(def-test length-is-limited ()
  "A list or vector holds at most 65,536 elements."
  (finishes (check-datum (make-list 65536 :initial-element 0)))
  (is-true (limit-refusal (make-list 65537 :initial-element 0) :length))
  (is-true (limit-refusal (make-array 5 :initial-element 0) :length :max-length 4)))

(def-test string-length-is-limited ()
  "A string holds at most 1,048,576 characters."
  (finishes (check-datum (make-string 1048576 :initial-element #\a)))
  (is-true (limit-refusal (make-string 1048577 :initial-element #\a) :string-length)))

(def-test values-are-limited-counting-characters ()
  "Values are counted in all, each list, vector, and atom as one and a string as its characters,
and their sum is limited."
  (is-false (limit-refusal (list 1 2) :values :max-values 3))
  (is-true (limit-refusal (list 1 2 3) :values :max-values 3))
  (is-false (limit-refusal "abcd" :values :max-values 4))
  (is-true (limit-refusal (list "abcd") :values :max-values 4)))

(def-test structure-reached-twice-counts-twice ()
  "Each occurrence of a structure reached twice counts against the limits, which bounds the
expansion of a heavily shared value."
  (let* ((tail (list 1 2))
         (value (list tail tail)))
    (is-false (limit-refusal value :values :max-values 7))
    (is-true (limit-refusal value :values :max-values 6))))

(def-test integer-bits-are-limited ()
  "An integer has at most 4,096 bits, and so does either integer of a ratio."
  (finishes (check-datum (list (expt 2 4095) (- (expt 2 4096)) (/ 1 (expt 2 4095)))))
  (is-true (limit-refusal (expt 2 4096) :integer-bits))
  (is-true (limit-refusal (/ (expt 3 2600) 2) :integer-bits))
  (is-true (limit-refusal (/ 1 (expt 2 4096)) :integer-bits)))

(def-test octets-are-limited ()
  "The octets a value is estimated to occupy when encoded are limited in all."
  (is-false (limit-refusal "abc" :octets :max-octets 5))
  (is-true (limit-refusal "abc" :octets :max-octets 4))
  (is-true (limit-refusal (make-list 3 :initial-element (make-string 10 :initial-element #\x))
                          :octets :max-octets 30)))

(def-test octets-are-estimated-by-type-count-and-content ()
  "Until the encoding is specified, a value's octets are one for its type, then an LEB128 count
or magnitude, then its contents: UTF-8 for text, four or eight octets for a float."
  (is (= 2 (datum-octets 127)))
  (is (= 3 (datum-octets 128)))
  (is (= 2 (datum-octets -1)))
  (is (= 3 (datum-octets 1/2)))
  (is (= 5 (datum-octets 1.0f0)))
  (is (= 9 (datum-octets 1.0d0)))
  (is (= 3 (datum-octets #\é)))
  (is (= 7 (datum-octets "été")))
  (is (= 1 (datum-octets t)))
  (is (= 1 (datum-octets nil)))
  (is (= 5 (datum-octets :key)))
  (is (= 8 (datum-octets (make-symbol-descriptor "P" "NAME"))))
  (is (= 6 (datum-octets (list 1 2)))))
