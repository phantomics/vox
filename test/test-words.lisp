;;;; test/test-words.lisp — Words, deadlines, completions, and call contexts (VOX-D6, VOX-D7,
;;;; VOX-D17, VOX-D19, VOX-D20).
;;;;
;;;; Pure unit tests — no threads, no I/O. The tests of deadlines read the internal real-time
;;;; clock and compare it with moments a second or more away.

(in-package #:vox-tests)
(in-suite words)

(def-test a-word-holds-its-fields ()
  "MAKE-WORD gives a word its operation, payload, buffers, deadline, authority, and chain flag;
its identifier is NIL until it is submitted."
  (let* ((deadline (deadline-after 5))
         (word (make-word :quote '(:symbol "ACME") :buffers '(:buffer-1) :deadline deadline
                                                   :authority :trader :chain t)))
    (assert-that word (instance-of 'word
                                   (has-accessors 'word-id nil
                                                  'word-operation :quote
                                                  'word-payload '(:symbol "ACME")
                                                  'word-buffers '(:buffer-1)
                                                  'word-deadline deadline
                                                  'word-authority :trader
                                                  'word-flags '(:chain))))
    (is-true (word-chained-p word))
    (is-false (word-chained-p (make-word :quote nil)))))

(def-test a-word-names-its-operation-by-a-keyword ()
  "A word's operation is a keyword, never a symbol that could select code by its name."
  (signals type-error (make-word 'car nil))
  (signals type-error (make-word "quote" nil)))

(def-test a-word-prints-as-a-plist-within-bounds ()
  "A word prints as a plist of its fields, for people, and prints even when its payload, not yet
checked, is circular."
  (is (search ":OPERATION :QUOTE" (prin1-to-string (make-word :quote '(:symbol "ACME")))))
  (is (stringp (prin1-to-string (make-word :quote (circular-list 1 2 3))))))

(def-test deadlines-are-moments-of-internal-real-time ()
  "A deadline seconds ahead has not passed, one at zero seconds has, and NIL is no deadline."
  (let ((ahead (deadline-after 60)))
    (is-false (deadline-passed-p ahead))
    (is (< 59 (seconds-until ahead) 61)))
  (is-true (deadline-passed-p (deadline-after 0)))
  (is-false (deadline-passed-p nil))
  (is (null (seconds-until nil))))

(def-test the-protocols-vocabularies-are-those-decided ()
  "The terminal statuses, the failure codes, the effect classes, and the defaults are those of
VOX-D8, VOX-D17, VOX-D18, and VOX-DRAFT-foundation-log-D7."
  (is (equal '(:succeeded :failed :refused :cancelled :skipped :unknown) *terminal-statuses*))
  (is (equal '(:unknown-operation :invalid-payload :unauthorized :deadline-exceeded :call-cycle
               :handler-error :internal)
             *failure-codes*))
  (is (equal '(:safe :idempotent :effecting) *effect-classes*))
  (is (= 10 *default-deadline*))
  (is (= 1800 *identifier-retention*)))

(def-test a-completion-is-resolved-once ()
  "A completion is pending until resolved; the first resolution sets its status, result, effect
class, and detail, and a later one changes nothing and returns false."
  (let ((completion (make-instance 'completion :word (make-word :quote nil))))
    (is (null (completion-status completion)))
    (is-true (resolve-completion completion :succeeded :result '(:bid 1) :effect :safe))
    (is-false (resolve-completion completion :cancelled))
    (assert-that completion
                 (has-accessors 'completion-status :succeeded
                                'completion-result '(:bid 1)
                                'completion-effect :safe
                                'completion-detail nil))))

(def-test a-completion-takes-only-terminal-statuses ()
  "A completion is resolved only with one of the terminal statuses."
  (signals error (resolve-completion (make-instance 'completion :word (make-word :quote nil))
                                     :done)))

(def-test there-is-no-call-context-outside-a-handler ()
  "VOX-CONTEXT is NIL outside a handler."
  (is (null (vox-context))))
