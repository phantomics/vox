;;;; package.lisp

(defpackage #:vox
  (:use #:cl)
  (:documentation "Vox (Votive Object eXchange): words describing work over data, carried between
endpoints by carriers, with payloads checked against profiles such as Datum.")
  (:export
   ;; Datum's refusals
   #:datum-error #:datum-error-path #:datum-error-value
   #:datum-outside-profile #:datum-cycle
   #:datum-limit-exceeded #:datum-error-limit #:datum-error-maximum
   #:datum-unresolved-symbol #:datum-error-package-name #:datum-error-symbol-name
   ;; Profiles and their limits
   #:profile #:profile-name #:*datum-profile* #:tighten-profile
   #:profile-max-depth #:profile-max-length #:profile-max-string-length
   #:profile-max-values #:profile-max-integer-bits #:profile-max-octets
   ;; Registries and symbol descriptors
   #:registry #:make-registry #:register-package #:unregister-package #:registered-packages
   #:symbol-descriptor #:make-symbol-descriptor #:symbol-descriptor-p
   #:symbol-descriptor-package #:symbol-descriptor-name
   ;; Checking, copying, and equality
   #:check-datum #:copy-datum #:datum-equal
   ;; Shapes
   #:invalid-shape #:invalid-shape-shape #:invalid-shape-reason
   #:shape-mismatch #:shape-mismatch-path #:shape-mismatch-reason
   #:shape-mismatch-expected #:shape-mismatch-value
   ;; Statuses, failure codes, effect classes, and defaults
   #:*terminal-statuses* #:*failure-codes* #:*effect-classes*
   #:*default-deadline* #:*identifier-retention*
   ;; Deadlines
   #:deadline-after #:deadline-passed-p
   ;; Words
   #:word #:make-word #:word-id #:word-operation #:word-payload #:word-buffers
   #:word-deadline #:word-authority #:word-flags #:word-chained-p #:word-plist
   ;; Completions
   #:completion #:completion-word #:completion-status #:completion-result
   #:completion-effect #:completion-detail
   ;; Call contexts
   #:call-context #:call-context-submitter #:call-context-authority #:call-context-deadline
   #:call-context-path #:call-context-word #:vox-context
   ;; Endpoints and operations
   #:endpoint #:make-endpoint #:endpoint-name #:endpoint-registry #:endpoint-profile
   #:endpoint-operations #:endpoint-failures #:*failures-kept*
   #:operation #:operation-name #:operation-effect #:operation-payload-shape
   #:operation-result-shape #:operation-authority #:operation-retention
   #:operation-documentation
   #:define-operation #:find-operation #:remove-operation
   #:authorize #:disclose-failure #:note-failure #:*disclosed-message-length*
   #:authorize-cancellation #:endpoint-worker-count #:stop-endpoint
   ;; Carriers and the submitting interface
   #:carrier #:carrier-client #:carrier-server
   #:vox-submit #:vox-await #:vox-resolved-p #:vox-cancel
   #:completion-carrier #:completion-deadline
   #:vox-timeout #:vox-timeout-waiting-for #:vox-timeout-seconds #:vox-timeout-completion
   #:vox-remote-error #:vox-remote-error-completion #:vox-remote-error-status
   #:vox-remote-error-detail
   #:wait-again #:retry-submission #:retry-allowed-p
   ;; The in-image carrier
   #:in-image-carrier #:make-in-image-carrier #:carrier-capacity
   #:carrier-completion-capacity #:carrier-chain-limit #:carrier-immediate-p
   ;; The fault-injecting carrier
   #:fault-carrier #:make-fault-carrier #:fault-carrier-inner #:fault-carrier-faults
   #:fault-carrier-grace #:fault-carrier-ended-p #:end-peer
   #:vox-unavailable #:vox-unavailable-carrier))
