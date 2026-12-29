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
   #:check-datum #:copy-datum #:datum-equal))
