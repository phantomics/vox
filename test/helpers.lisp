;;;; test/helpers.lisp — Suite hierarchy, runners, and fixtures for Vox.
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

(def-suite datum
  :description "The Datum profile within one image: checking, copying, symbols, limits, and equality"
  :in vox)

(def-suite datum-values
  :description "The kinds of value Datum accepts and refuses, cycles, and structure reached twice"
  :in datum)

(def-suite datum-copying
  :description "Copies made by copy-datum: fresh trees, simple strings and vectors, canonical NaNs"
  :in datum)

(def-suite datum-symbols
  :description "Symbols and descriptors crossing under a receiver's registry, never interned"
  :in datum)

(def-suite datum-limits
  :description "The Datum profile's limits, their defaults and tightening, and the estimate of octets"
  :in datum)

(def-suite datum-equality
  :description "Equality of Datum values as the format defines it"
  :in datum)

(def-suite protocol
  :description "Words, completions, endpoints, operations, shapes, and the serving path every
carrier uses"
  :in vox)

(def-suite shapes
  :description "The shape language: well-formed shapes, and values matched against them"
  :in protocol)

(def-suite words
  :description "Words, deadlines, completions, and call contexts"
  :in protocol)

(def-suite operations
  :description "Endpoints, their operation tables, define-operation, and :describe"
  :in protocol)

(def-suite serving
  :description "Serving a word at an endpoint: refusals, authorization, handlers, failures as data"
  :in protocol)

;;; Runners (Spec.Square.md §11)

(defparameter *fast-suites* '(systems datum protocol)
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

;;; Factories (Spec.Square.md §7)

(defun make-test-registry ()
  "A fresh registry of the one package the tests register, VOX-TESTS-REGISTERED."
  (make-registry '#:vox-tests-registered))

;;; Builders (Spec.Square.md §7)

(defmacro refusal (&body body)
  "Run BODY and return the DATUM-ERROR it signals, or NIL if it signals none."
  `(handler-case (progn ,@body nil)
     (datum-error (condition) condition)))

(defun nested-lists (depth)
  "DEPTH lists, each the only element of the one enclosing it."
  (let ((value nil))
    (dotimes (i depth value)
      (setf value (list value)))))

(defun circular-list (&rest elements)
  "A list of ELEMENTS whose last cons points back to its first."
  (let ((list (copy-list elements)))
    (setf (cdr (last list)) list)
    list))

(defmacro mismatch-of (&body body)
  "Run BODY and return the SHAPE-MISMATCH it signals, or NIL if it signals none."
  `(handler-case (progn ,@body nil)
     (shape-mismatch (condition) condition)))

(defmacro shape-invalidity (&body body)
  "Run BODY and return the INVALID-SHAPE it signals, or NIL if it signals none."
  `(handler-case (progn ,@body nil)
     (invalid-shape (condition) condition)))

(defun make-test-endpoints ()
  "Two fresh endpoints, :server and :client, each registering VOX-TESTS-REGISTERED."
  (values (make-endpoint :name :server :registry (make-test-registry))
          (make-endpoint :name :client :registry (make-test-registry))))

(defun serve-now (server word &key client authority (deadline (deadline-after 10)))
  "Serve WORD at SERVER on this thread, as a carrier would, submitted by CLIENT: receive its
payload, then serve it with a call context of AUTHORITY and DEADLINE. Return the status, the
result, the detail, and the effect class."
  (let ((client (or client (make-endpoint :name :client :registry (make-test-registry)))))
    (unless (word-id word)
      (setf (word-id word) (next-word-id client)))
    (multiple-value-bind (payload refusal) (receive-payload server word)
      (if refusal
          (values :refused nil refusal
                  (let ((operation (find-operation server (word-operation word))))
                    (and operation (operation-effect operation))))
          (serve-word server word payload
                      (make-call-context :submitter client :authority authority
                                         :deadline deadline :path (list client)
                                         :word word))))))
