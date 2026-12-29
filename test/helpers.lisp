;;;; test/helpers.lisp — Suite hierarchy and runners for Vox.
;;;;
;;;; Square-conforming (see Spec.Square.md §6, §7, §11). This file defines the whole suite
;;;; hierarchy, the two exported runners, and the fixtures the test files share. It loads after
;;;; package.lisp and before every test-*.lisp file.

(in-package #:vox-tests)

;;; Suite hierarchy (Spec.Square.md §6)

(def-suite vox
  :description "Root suite for all Vox tests")

(def-suite systems
  :description "The systems vox and vox/test: the dependencies and the behaviour of them Vox relies on"
  :in vox)

;;; Runners (Spec.Square.md §11)

(defparameter *fast-suites* '(systems)
  "The child suites run when slow suites are skipped; every suite but those named *-slow.")

(defun run-all-tests (&key skip-slow)
  "Run all Vox test suites. Return T if all pass.
When SKIP-SLOW is true, omit the *-slow suites."
  (let ((results (if skip-slow
                     (loop for suite in *fast-suites* nconc (run suite))
                     (run 'vox))))
    (explain! results)
    (results-status results)))

(defun %resolve-suite-name (name)
  "Resolve a suite NAME (keyword, string, or symbol) to the interned symbol."
  (etypecase name
    (keyword (find-symbol (symbol-name name) '#:vox-tests))
    (string  (find-symbol (string-upcase name) '#:vox-tests))
    (symbol  name)))

(defun run-suite (suite-name)
  "Run a single named suite, given as a keyword, string, or symbol. Return T if all pass."
  (let ((results (run (%resolve-suite-name suite-name))))
    (explain! results)
    (results-status results)))
