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
  :description "The systems vox and vox/test: the dependencies and the behaviour of them Vox
relies on"
  :in vox)

(def-suite datum
  :description "The Datum profile within one image: checking, copying, symbols, limits, and
equality"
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
  :description "The Datum profile's limits, their defaults and tightening, and the estimate of
octets"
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

(def-suite carriers
  :description "Carriers: the conformance suite every carrier passes, and each carrier's own tests"
  :in vox)

;;; The carrier conformance suite (VOX-0002, "Testing every carrier alike") is written once, in
;;; the files test-submitting.lisp to test-faults.lisp, with DEF-CONFORMANCE-TEST, and run
;;; against every carrier of *CONFORMANCE-CARRIERS*: each test is defined once for each carrier,
;;; in that carrier's suite of the test's topic. Each carrier's suites are listed here.

(def-suite conformance-in-image
  :description "The carrier conformance suite, run against the in-image carrier"
  :in carriers)

(def-suite in-image-submitting
  :description "Submitting and awaiting, remote errors and their restarts, timeouts"
  :in conformance-in-image)

(def-suite in-image-admission
  :description "Places for words and for completions, admitted whole or not at all"
  :in conformance-in-image)

(def-suite in-image-chains
  :description "Chains carried out in order, ended by a word that does not succeed"
  :in conformance-in-image)

(def-suite in-image-cancellation
  :description "Withdrawing words that have not started, and who may withdraw them"
  :in conformance-in-image)

(def-suite in-image-nesting
  :description "Calls made from handlers: inline calls, cycles, call graphs, propagated deadlines"
  :in conformance-in-image)

(def-suite in-image-workers
  :description "A worker lost in a handler, its word's outcome unknown, and its replacement"
  :in conformance-in-image)

(def-suite in-image-authorization
  :description "Authorization of operations, sessions, objects, and buffers, decided apart"
  :in conformance-in-image)

(def-suite in-image-duplicates
  :description "Duplicates of a word suppressed where its operation promises it"
  :in conformance-in-image)

(def-suite in-image-faults
  :description "Words and completions lost, delayed, duplicated, and reordered, and a peer ended,
by a fault carrier wrapping the carrier under test"
  :in conformance-in-image)

(def-suite conformance-wrapped
  :description "The carrier conformance suite, run against the in-image carrier wrapped in a fault
carrier injecting no faults"
  :in carriers)

(def-suite wrapped-submitting
  :description "Submitting and awaiting, remote errors and their restarts, timeouts"
  :in conformance-wrapped)

(def-suite wrapped-admission
  :description "Places for words and for completions, admitted whole or not at all"
  :in conformance-wrapped)

(def-suite wrapped-chains
  :description "Chains carried out in order, ended by a word that does not succeed"
  :in conformance-wrapped)

(def-suite wrapped-cancellation
  :description "Withdrawing words that have not started, and who may withdraw them"
  :in conformance-wrapped)

(def-suite wrapped-nesting
  :description "Calls made from handlers: inline calls, cycles, call graphs, propagated deadlines"
  :in conformance-wrapped)

(def-suite wrapped-workers
  :description "A worker lost in a handler, its word's outcome unknown, and its replacement"
  :in conformance-wrapped)

(def-suite wrapped-authorization
  :description "Authorization of operations, sessions, objects, and buffers, decided apart"
  :in conformance-wrapped)

(def-suite wrapped-duplicates
  :description "Duplicates of a word suppressed where its operation promises it"
  :in conformance-wrapped)

(def-suite wrapped-faults
  :description "Words and completions lost, delayed, duplicated, and reordered, and a peer ended,
by a fault carrier wrapping the carrier under test"
  :in conformance-wrapped)

(def-suite in-image
  :description "The in-image carrier's own: its defaults, its endpoint's named and parallel workers,
stopping, and immediate mode"
  :in carriers)

(def-suite effects
  :description "The worked effects executor: effects queued while acting, committed as a chain,
discarded if the act fails, and reported for reconciliation"
  :in vox)

;;; Runners (Spec.Square.md §11)

(defparameter *fast-suites* '(systems datum protocol carriers effects)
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

;;; Fixtures for threads (Spec.Square.md §7). Every endpoint a test of the in-image carrier makes
;;; is stopped when the test ends, so that no worker outlives it; a gate holds a handler until
;;; the test opens it, waiting no more than seconds, so that a failing test cannot hang.

(defun make-test-endpoint (&rest arguments &key (class 'endpoint) &allow-other-keys)
  "A fresh endpoint of CLASS whose registry has VOX-TESTS-REGISTERED, made with ARGUMENTS."
  (let ((arguments (loop for (key value) on arguments by #'cddr
                         unless (eq key :class) collect key and collect value)))
    (if (eq class 'endpoint)
        (apply #'make-endpoint :registry (make-test-registry) arguments)
        (apply #'make-instance class :registry (make-test-registry) :profile *datum-profile*
               arguments))))

(defmacro with-test-endpoints (bindings &body body)
  "Bind each of BINDINGS, (VARIABLE &rest MAKE-TEST-ENDPOINT-ARGUMENTS), to a fresh endpoint whose
registry has VOX-TESTS-REGISTERED, of the class given by :CLASS if any, run BODY, and stop every
endpoint, whatever BODY does."
  `(let ,(mapcar (lambda (binding)
                   `(,(first binding) (make-test-endpoint ,@(rest binding))))
                 bindings)
     (unwind-protect (progn ,@body)
       ,@(mapcar (lambda (binding) `(stop-endpoint ,(first binding))) bindings))))

(defun make-gate ()
  "A gate: a queue through which a test lets handlers pass, or learns that they have arrived."
  (lparallel.queue:make-queue))

(defun open-gate (gate &optional (count 1))
  "Let COUNT waiters pass GATE."
  (dotimes (i count)
    (lparallel.queue:push-queue t gate)))

(defun pass-gate (gate &optional (seconds 5))
  "Wait at most SECONDS to pass GATE. True if it opened."
  (nth-value 1 (lparallel.queue:try-pop-queue gate :timeout seconds)))

(defmacro waiting-once-more (&body body)
  "Run BODY, a wait for a completion, waiting once more if the first wait, which ends at the
word's deadline, times out."
  (let ((waited (gensym)))
    `(let ((,waited nil))
       (handler-bind ((vox-timeout (lambda (condition)
                                     (declare (ignore condition))
                                     (unless ,waited
                                       (setf ,waited t)
                                       (invoke-restart 'wait-again)))))
         ,@body))))

(defun outcome (completion &key (timeout 5))
  "Await COMPLETION, waiting at most TIMEOUT seconds past its deadline, and return its result and
:SUCCEEDED, or NIL and the status it ended with."
  (handler-case (values (waiting-once-more (vox-await completion :timeout timeout)) :succeeded)
    (vox-remote-error (condition) (values nil (vox-remote-error-status condition)))))

(defun completion-ended (completion &optional (seconds 5))
  "Wait for COMPLETION to be resolved, at most SECONDS past its deadline, without signalling;
return its status."
  (handler-case (waiting-once-more (vox-await completion :timeout seconds))
    (error () nil))
  (completion-status completion))

;;; The conformance suite's carriers (VOX-0002, "Testing every carrier alike")

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *conformance-carriers*
    '((in-image make-in-image-carrier)
      (wrapped make-wrapped-carrier))
    "Each carrier the conformance suite runs against: its name, which prefixes its suites and its
tests, and the function that makes one, of the keywords :client, :server, :capacity,
:completion-capacity, and :chain-limit.")

  (defvar *conformance-topic* nil
    "The topic of the conformance tests being defined, set by IN-CONFORMANCE-TOPIC as IN-SUITE
sets a suite.")

  (defun conformance-symbol (&rest parts)
    "The symbol in VOX-TESTS named by PARTS, joined."
    (intern (format nil "~{~a~}" parts) '#:vox-tests)))

(defun make-wrapped-carrier (&rest arguments)
  "An in-image carrier made with ARGUMENTS, wrapped in a fault carrier injecting no faults."
  (make-fault-carrier :inner (apply #'make-in-image-carrier arguments)))

(defvar *carrier-maker* #'make-in-image-carrier
  "The function making the carrier a conformance test runs against.")

(defun make-test-carrier (&rest arguments &key client server capacity completion-capacity
                                               chain-limit)
  "Make a carrier of the kind under test, from CLIENT to SERVER, with the places and chain limit
given, or the carrier's defaults."
  (declare (ignore client server capacity completion-capacity chain-limit))
  (apply *carrier-maker* (loop for (key value) on arguments by #'cddr
                               when value collect key and collect value)))

(defmacro in-conformance-topic (topic)
  "Define the conformance tests that follow in the suites of TOPIC, one for each carrier."
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (setf *conformance-topic* ',topic)))

(defmacro def-conformance-test (name docstring &body body)
  "Define, for each carrier of *CONFORMANCE-CARRIERS*, the test CARRIER/NAME in the suite
CARRIER-TOPIC, whose BODY runs with MAKE-TEST-CARRIER making that carrier."
  (check-type docstring string)
  (unless *conformance-topic*
    (error "DEF-CONFORMANCE-TEST ~s precedes IN-CONFORMANCE-TOPIC." name))
  `(progn
     ,@(loop for (carrier maker) in *conformance-carriers*
             collect `(def-test ,(conformance-symbol carrier "/" name)
                          (:suite ,(conformance-symbol carrier "-" *conformance-topic*))
                        ,docstring
                        (let ((*carrier-maker* #',maker))
                          ,@body)))))
