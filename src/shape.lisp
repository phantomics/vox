;;;; shape.lisp

(in-package #:vox)

;;; The shape language (VOX-D21). A shape is a type expression, itself Datum, so that :describe
;;; returns it as written:
;;;
;;;   atoms     :integer :ratio :rational :single-float :double-float :float :number :character
;;;             :string :keyword :symbol :descriptor :boolean :null :any
;;;   compound  (:list T) (:vector T) (:or T ...) (:member value ...)
;;;             (:plist (field ...) [:open t])
;;;   field     (key [:type T] [:required t] [:doc "..."])
;;;
;;; A field's type is :any if not given. :symbol accepts any resolved symbol, keywords, T, and
;;; NIL among them; :descriptor accepts a symbol descriptor, and only a shape that names it
;;; anywhere lets descriptors arrive; :any accepts any Datum but a descriptor.

(defparameter *atomic-types*
  '(:integer :ratio :rational :single-float :double-float :float :number :character :string
    :keyword :symbol :descriptor :boolean :null :any)
  "The atomic types of the shape language.")

(defun shape-invalid (shape reason &rest arguments)
  "Signal that SHAPE is not well formed, for the REASON formatted with ARGUMENTS."
  (error 'invalid-shape :shape shape :reason (apply #'format nil reason arguments)))

(defun proper-list-p (value)
  "True if VALUE is a proper list."
  (handler-case (list-length value)
    (type-error () nil)))

(defun field-type (field)
  "The type of the plist FIELD, :any if it gives none."
  (getf (rest field) :type :any))

(defun field-required-p (field)
  "True if the plist FIELD is required."
  (getf (rest field) :required))

(defun check-field (field)
  "Signal INVALID-SHAPE unless FIELD is a well-formed field of a plist shape."
  (unless (and (consp field) (proper-list-p field) (keywordp (first field)))
    (shape-invalid field "a field is a list of a keyword and its options."))
  (let ((options (rest field))
        (seen '()))
    (unless (evenp (length options))
      (shape-invalid field "a field's options are a plist."))
    (loop for (option value) on options by #'cddr
          do (when (member option seen)
               (shape-invalid field "a field names each option once."))
             (push option seen)
             (case option
               (:type (check-type-expression value))
               (:required (unless (member value '(t nil))
                            (shape-invalid field ":required is T or NIL.")))
               (:doc (unless (stringp value)
                       (shape-invalid field ":doc is a string.")))
               (t (shape-invalid field "~s is not an option of a field; the options are :type, ~
                                        :required, and :doc." option))))))

(defun check-plist-type (type)
  "Signal INVALID-SHAPE unless TYPE is a well-formed (:plist (field ...) [:open t])."
  (destructuring-bind (&optional (fields nil fieldsp) &rest options) (rest type)
    (unless (and fieldsp (proper-list-p fields))
      (shape-invalid type "a plist shape gives a list of fields."))
    (unless (and (evenp (length options))
                 (loop for (option value) on options by #'cddr
                       always (and (eq option :open) (member value '(t nil))))
                 (<= (length options) 2))
      (shape-invalid type "a plist shape's only option is :open, T or NIL."))
    (mapc #'check-field fields)
    (let ((keys (mapcar #'first fields)))
      (unless (= (length keys) (length (remove-duplicates keys)))
        (shape-invalid type "a plist shape names each key once.")))))

(defun check-type-expression (type)
  "Signal INVALID-SHAPE unless TYPE is a well-formed type expression."
  (cond ((keywordp type)
         (unless (member type *atomic-types*)
           (shape-invalid type "~s is not a type; the atomic types are ~{~s~^ ~}."
                          type *atomic-types*)))
        ((and (consp type) (proper-list-p type))
         (case (first type)
           ((:list :vector)
            (unless (= (length type) 2)
              (shape-invalid type "~s takes one type, of its elements." (first type)))
            (check-type-expression (second type)))
           (:or (unless (rest type)
                  (shape-invalid type ":or takes one or more types."))
            (mapc #'check-type-expression (rest type)))
           (:member (unless (rest type)
                      (shape-invalid type ":member takes one or more values.")))
           (:plist (check-plist-type type))
           (t (shape-invalid type "a compound type begins with :list, :vector, :or, :member, ~
                                   or :plist."))))
        (t (shape-invalid type "a type is a keyword or a list."))))

(defun check-shape (shape)
  "Return SHAPE if it is a well-formed shape: Datum, and a type expression of the shape language
(VOX-D21). Otherwise signal INVALID-SHAPE."
  (handler-case (check-datum shape)
    (datum-error (condition)
      (shape-invalid shape "a shape is Datum, and this is not: ~a" condition)))
  (check-type-expression shape)
  shape)

(defun shape-accepts-descriptors-p (shape)
  "True if SHAPE names the type :descriptor anywhere, so that symbols that do not resolve may
arrive as descriptors where it allows them (VOX-D5, VOX-D21)."
  (labels ((names-p (type)
             (cond ((eq type :descriptor) t)
                   ((atom type) nil)
                   (t (case (first type)
                        ((:list :vector) (names-p (second type)))
                        (:or (some #'names-p (rest type)))
                        (:plist (some (lambda (field) (names-p (field-type field)))
                                      (second type))))))))
    (and shape (names-p shape))))

(defun summarize-type (type)
  "TYPE as a mismatch reports it: a plist shape as :plist, without its fields."
  (if (atom type)
      type
      (case (first type)
        (:plist :plist)
        ((:list :vector :or) (cons (first type) (mapcar #'summarize-type (rest type))))
        (t type))))

;;; Matching. MATCH returns NIL when VALUE matches TYPE, and otherwise a list of the arguments
;;; of the first mismatch, its path reversed, so that :or can try each alternative.

(defun mismatch-at (path reason expected value)
  (list :path path :reason reason :expected expected :value value))

(defun find-descriptor (value path)
  "Find the first symbol descriptor within VALUE, at the reversed PATH. Return it, its reversed
path, and true; or NIL, NIL, and NIL if VALUE holds none."
  (flet ((search-elements (elements)
           (let ((index 0))
             (map nil (lambda (element)
                        (multiple-value-bind (found found-path foundp)
                            (find-descriptor element (cons index path))
                          (when foundp
                            (return-from find-descriptor (values found found-path t))))
                        (incf index))
                  elements)
             (values nil nil nil))))
    (cond ((symbol-descriptor-p value) (values value path t))
          ((consp value) (search-elements value))
          ((and (vectorp value) (not (stringp value))) (search-elements value))
          (t (values nil nil nil)))))

(defun atom-matches-p (type value)
  "True if VALUE is of the atomic TYPE, :any aside."
  (ecase type
    (:integer (integerp value))
    (:ratio (typep value 'ratio))
    (:rational (rationalp value))
    (:single-float (typep value 'single-float))
    (:double-float (typep value 'double-float))
    (:float (floatp value))
    (:number (realp value))
    (:character (characterp value))
    (:string (stringp value))
    (:keyword (keywordp value))
    (:symbol (symbolp value))
    (:descriptor (symbol-descriptor-p value))
    (:boolean (or (eq value t) (null value)))
    (:null (null value))))

(defun match-elements (elements type path)
  "Match each element of the sequence ELEMENTS against TYPE; return the first mismatch."
  (let ((index 0))
    (map nil (lambda (element)
               (let ((mismatch (match element type (cons index path))))
                 (when mismatch (return-from match-elements mismatch)))
               (incf index))
         elements)
    nil))

(defun match-plist (value type path)
  "Match VALUE against the plist shape TYPE."
  (destructuring-bind (fields &key open) (rest type)
    (unless (proper-list-p value)
      (return-from match-plist (mismatch-at path :type :plist value)))
    (let ((seen '()))
      (loop for tail on value by #'cddr
            for index from 0 by 2
            do (destructuring-bind (key &optional (element nil elementp) &rest more) tail
                 (declare (ignore more))
                 (unless elementp
                   (return-from match-plist (mismatch-at path :malformed :plist value)))
                 (unless (keywordp key)
                   (return-from match-plist
                     (mismatch-at (cons index path) :malformed :keyword key)))
                 (when (member key seen)
                   (return-from match-plist (mismatch-at (cons key path) :malformed nil key)))
                 (push key seen)
                 (let ((field (find key fields :key #'first)))
                   (cond (field (let ((mismatch (match element (field-type field)
                                                       (cons key path))))
                                  (when mismatch (return-from match-plist mismatch))))
                         ((not open)
                          (return-from match-plist
                            (mismatch-at (cons key path) :unexpected nil element)))))))
      (dolist (field fields nil)
        (when (and (field-required-p field) (not (member (first field) seen)))
          (return (mismatch-at (cons (first field) path) :missing
                               (summarize-type (field-type field)) nil)))))))

(defun match (value type path)
  "Match VALUE, at the reversed PATH, against the type expression TYPE. Return NIL if it matches,
and otherwise the first mismatch."
  (cond ((eq type :any)
         (multiple-value-bind (found found-path foundp) (find-descriptor value path)
           (when foundp
             (mismatch-at found-path :type :any found))))
        ((keywordp type)
         (unless (atom-matches-p type value)
           (mismatch-at path :type type value)))
        (t (ecase (first type)
             (:list (if (proper-list-p value)
                        (match-elements value (second type) path)
                        (mismatch-at path :type (summarize-type type) value)))
             (:vector (if (and (vectorp value) (not (stringp value)))
                          (match-elements value (second type) path)
                          (mismatch-at path :type (summarize-type type) value)))
             (:or (if (some (lambda (alternative) (null (match value alternative path)))
                            (rest type))
                      nil
                      (mismatch-at path :type (summarize-type type) value)))
             (:member (if (member value (rest type) :test #'datum-equal)
                          nil
                          (mismatch-at path :type type value)))
             (:plist (match-plist value type path))))))

(defun match-shape (value shape)
  "Return VALUE if it matches SHAPE, a well-formed shape (VOX-D21), and otherwise signal a
SHAPE-MISMATCH naming the first mismatch and the keys and indices leading to it."
  (let ((mismatch (match value shape '())))
    (when mismatch
      (destructuring-bind (&key path reason expected value) mismatch
        (error 'shape-mismatch :path (reverse path) :reason reason
                               :expected expected :value value)))
    value))
