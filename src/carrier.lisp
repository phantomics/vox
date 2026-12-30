;;;; carrier.lisp

(in-package #:vox)

;;; Carriers (VOX-D6, VOX-D7). A carrier connects a submitting endpoint to a serving one. Every
;;; carrier implements VOX-SUBMIT and CANCEL-WORD; awaiting and testing a completion are the
;;; same on every carrier, since the carrier moves each outcome into the completion the
;;; submitter holds as soon as it is written.

(defclass carrier ()
  ((client :initarg :client :reader carrier-client
           :documentation "The endpoint that submits words through it.")
   (server :initarg :server :reader carrier-server
           :documentation "The endpoint that serves them."))
  (:documentation "A carrier of words from a submitting endpoint to a serving one (VOX-D6)."))

(defmethod print-object ((carrier carrier) stream)
  (print-unreadable-object (carrier stream :type t)
    (format stream "~s to ~s" (endpoint-name (carrier-client carrier))
            (endpoint-name (carrier-server carrier)))))

(defgeneric vox-submit (carrier words &key timeout)
  (:documentation "Submit WORDS through CARRIER: a word, or a list of words to be carried out in
order as a chain (VOX-D10). Return the word's completion, or a list of the chain's, as soon as
the words are admitted, waiting at most TIMEOUT seconds for places in the carrier's queues, and
never past the words' deadline; if none open, signal VOX-TIMEOUT and queue nothing (VOX-D7)."))

(defgeneric cancel-word (carrier completion)
  (:documentation "Withdraw from CARRIER the word COMPLETION completes, if it has not started, and
resolve COMPLETION as :cancelled. Return true if the word was withdrawn."))

(defun vox-resolved-p (completion)
  "True if COMPLETION's word has ended, without waiting (VOX-D7)."
  (and (completion-status completion) t))

(defun vox-cancel (completion)
  "Withdraw the word COMPLETION completes, if it has not started; it then completes with the
status :cancelled. Return true if it was withdrawn, and false if it had already started or ended,
or its serving endpoint does not authorize the cancellation (VOX-D7, VOX-D20)."
  (let ((carrier (completion-carrier completion)))
    (and carrier
         (not (completion-status completion))
         (cancel-word carrier completion))))

(defun await-limit (completion timeout first)
  "The seconds a wait for COMPLETION may last: TIMEOUT, or on a wait after the first,
*DEFAULT-DEADLINE*; on the first, no later than the word's deadline; and within a handler, no
later than the handler's own deadline (VOX-D19). NIL for no limit."
  (let ((limits (remove nil (list (or timeout (and (not first) *default-deadline*))
                                  (and first (seconds-until (completion-deadline completion)))
                                  (and *call-context*
                                       (seconds-until (call-context-deadline *call-context*)))))))
    (and limits (reduce #'min limits))))

(defun wait-for-completion (completion seconds)
  "Wait for COMPLETION to be resolved, at most SECONDS if they are not NIL. True if it was."
  (let ((end (and seconds (+ (get-internal-real-time)
                             (ceiling (* seconds internal-time-units-per-second)))))
        (lock (completion-lock completion))
        (resolved (completion-condition-variable completion)))
    (bt2:with-lock-held (lock)
      (loop
        (when (completion-status completion)
          (return t))
        (if end
            (let ((left (- end (get-internal-real-time))))
              (when (<= left 0)
                (return nil))
              (bt2:condition-wait resolved lock :timeout (/ left internal-time-units-per-second)))
            (bt2:condition-wait resolved lock))))))

(defun retry-allowed-p (completion)
  "True if the word COMPLETION completes may be submitted again (VOX-D18): it did not run, being
refused, cancelled, or skipped; its operation is safe or idempotent; or its operation is effecting
and suppresses duplicates of its identifier."
  (let ((carrier (completion-carrier completion))
        (word (completion-word completion)))
    (and carrier
         (or (member (completion-status completion) '(:refused :cancelled :skipped))
             (member (completion-effect completion) '(:safe :idempotent))
             (and (eq (completion-effect completion) :effecting)
                  (let ((operation (find-operation (carrier-server carrier)
                                                   (word-operation word))))
                    (and operation (operation-retention operation)))))
         t)))

(defun deliver (completion timeout)
  "The result of the resolved COMPLETION, or, if its word did not succeed, a VOX-REMOTE-ERROR
signalled with the caller's restarts (VOX-D8, VOX-D18)."
  (if (eq (completion-status completion) :succeeded)
      (completion-result completion)
      (restart-case (error 'vox-remote-error :completion completion
                                             :status (completion-status completion)
                                             :detail (completion-detail completion))
        (retry-submission ()
          :test (lambda (condition) (declare (ignore condition)) (retry-allowed-p completion))
          :report "Submit the word again, under its own identifier, and await it."
          (vox-await (vox-submit (completion-carrier completion) (completion-word completion)
                                 :timeout timeout)
                     :timeout timeout))
        (use-value (value)
          :report "Return a value in place of the word's result."
          :interactive (lambda ()
                         (format *query-io* "~&Value to use (evaluated): ")
                         (list (eval (read *query-io*))))
          value)
        (abort ()
          :report "Abandon the word's result, and return NIL."
          nil))))

(defun vox-await (completion &key timeout)
  "Wait for COMPLETION's word to end, and return its result, or signal VOX-REMOTE-ERROR if it did
not succeed. The wait lasts at most TIMEOUT seconds and ends at the word's deadline in any case,
and within a handler at the handler's own; then VOX-TIMEOUT is signalled, with the restarts
WAIT-AGAIN, which waits another TIMEOUT or *DEFAULT-DEADLINE* seconds, and ABORT, which abandons
the completion and returns NIL: the word is not withdrawn, and its result is discarded when it
arrives (VOX-D7, VOX-D19)."
  (let ((first t))
    (loop
      (let ((seconds (await-limit completion timeout first)))
        (when (wait-for-completion completion seconds)
          (return (deliver completion timeout)))
        (restart-case (error 'vox-timeout :waiting-for :completion :seconds seconds
                                          :completion completion)
          (wait-again ()
            :report "Wait again for the word's outcome."
            (setf first nil))
          (abort ()
            :report "Abandon the completion, and return NIL."
            (return nil)))))))
