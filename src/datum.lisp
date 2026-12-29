;;;; datum.lisp

(in-package #:vox)

;;; Profiles and their limits (VOX-D3, VOX-D11)

(defparameter *profile-limits*
  '((:max-depth profile-max-depth :depth)
    (:max-length profile-max-length :length)
    (:max-string-length profile-max-string-length :string-length)
    (:max-values profile-max-values :values)
    (:max-integer-bits profile-max-integer-bits :integer-bits)
    (:max-octets profile-max-octets :octets))
  "Each limit of a profile: its initarg, its reader, and the kind a refusal names (VOX-D11). The
Datum profile's defaults are the initforms of PROFILE's slots.")

(defclass profile ()
  ((name :initarg :name :initform :datum :reader profile-name
         :documentation "A keyword naming the profile.")
   (max-depth :initarg :max-depth :initform 64 :reader profile-max-depth
              :documentation "The most lists and vectors that may enclose one another.")
   (max-length :initarg :max-length :initform 65536 :reader profile-max-length
               :documentation "The most elements in one list or vector.")
   (max-string-length :initarg :max-string-length :initform 1048576
                      :reader profile-max-string-length
                      :documentation "The most characters in one string.")
   (max-values :initarg :max-values :initform 1048576 :reader profile-max-values
               :documentation "The most values in all, a string counting as its characters.")
   (max-integer-bits :initarg :max-integer-bits :initform 4096 :reader profile-max-integer-bits
                     :documentation "The most bits in an integer, or in either integer of a ratio.")
   (max-octets :initarg :max-octets :initform 16777216 :reader profile-max-octets
               :documentation "The most octets the value may occupy when encoded."))
  (:documentation "A payload profile: the kinds of value it accepts, and the limits within which
it accepts them. A profile of higher limits than the Datum profile's is a profile of its own,
under a name of its own (VOX-D11)."))

(defmethod print-object ((profile profile) stream)
  (print-unreadable-object (profile stream :type t)
    (format stream "~s" (profile-name profile))))

(defparameter *datum-profile* (make-instance 'profile :name :datum)
  "The Datum profile, with its default limits (VOX-D11).")

(defun tighten-profile (profile &rest limits &key max-depth max-length max-string-length
                                                  max-values max-integer-bits max-octets)
  "Return a profile of PROFILE's name whose limits are those given in LIMITS and otherwise
PROFILE's. An endpoint may lower a limit for what it receives, but not raise it (VOX-D11)."
  (declare (ignore max-depth max-length max-string-length max-values max-integer-bits
                   max-octets))
  (let ((initargs (list :name (profile-name profile))))
    (loop for (initarg reader) in *profile-limits*
          for current = (funcall reader profile)
          for given = (getf limits initarg current)
          do (unless (typep given '(integer 1))
               (error "The limit ~s must be a positive integer, not ~s." initarg given))
             (when (> given current)
               (error "The limit ~s may be lowered but not raised: ~d exceeds ~s's ~d."
                      initarg given (profile-name profile) current))
             (setf initargs (list* initarg given initargs)))
    (apply #'make-instance 'profile initargs)))

;;; Registries of packages (VOX-D5)

(defclass registry ()
  ((packages :initform nil :reader registered-packages
             :documentation "The names of the registered packages. The list is replaced, never
altered, so that a reader needs no lock.")
   (lock :initform (bt2:make-lock :name "Vox registry") :reader registry-lock))
  (:documentation "The packages whose external symbols an endpoint resolves when it receives a
value (VOX-D5). Packages are held by their names, never their nicknames."))

(defun register-package (registry package)
  "Register PACKAGE, a package designator, in REGISTRY, under the package's name. Return the
name."
  (let ((name (package-name (or (find-package package)
                                (error "There is no package named ~s to register." package)))))
    (bt2:with-lock-held ((registry-lock registry))
      (unless (member name (registered-packages registry) :test #'string=)
        (setf (slot-value registry 'packages) (cons name (registered-packages registry)))))
    name))

(defun unregister-package (registry package)
  "Remove PACKAGE, a package or the name of one, from REGISTRY. Return true if it was registered."
  (let ((name (if (packagep package) (package-name package) (string package))))
    (bt2:with-lock-held ((registry-lock registry))
      (let ((names (registered-packages registry)))
        (when (member name names :test #'string=)
          (setf (slot-value registry 'packages) (remove name names :test #'string=))
          t)))))

(defun make-registry (&rest packages)
  "Make a registry of PACKAGES, each a package designator."
  (let ((registry (make-instance 'registry)))
    (dolist (package packages registry)
      (register-package registry package))))

(defun package-registered-p (registry name)
  "True if the package named NAME is registered in REGISTRY."
  (and (member name (registered-packages registry) :test #'string=) t))

;;; Symbol descriptors (VOX-D5)

(defun simple-character-string (string)
  "A fresh simple string of characters holding STRING's active elements."
  (let ((copy (make-string (length string))))
    (replace copy string)))

(defstruct (symbol-descriptor (:constructor %make-symbol-descriptor (package name))
                              (:copier nil))
  "A symbol named by the names of its package and of itself, never interned or resolved but when
it crosses to a receiver whose registry resolves it (VOX-D5). It is the same Datum value as the
symbol it names (VOX-D22)."
  (package "" :type simple-string :read-only t)
  (name "" :type simple-string :read-only t))

(defun make-symbol-descriptor (package-name symbol-name)
  "Make a descriptor of the symbol named SYMBOL-NAME in the package named PACKAGE-NAME."
  (check-type package-name string)
  (check-type symbol-name string)
  (%make-symbol-descriptor (simple-character-string package-name)
                           (simple-character-string symbol-name)))

(defmethod print-object ((descriptor symbol-descriptor) stream)
  (print-unreadable-object (descriptor stream :type t)
    (format stream "~s ~s" (symbol-descriptor-package descriptor)
            (symbol-descriptor-name descriptor))))

(defun resolve-symbol (registry package-name symbol-name)
  "Resolve the symbol named SYMBOL-NAME in the package named PACKAGE-NAME through REGISTRY,
without interning anything. Return the symbol and true, or NIL and NIL if it does not resolve.
T and NIL always resolve; a keyword resolves if the image has it; any other symbol resolves only
if its package is registered, is found by its name, and has the symbol as an external one."
  (cond ((and (string= package-name "COMMON-LISP") (string= symbol-name "T"))
         (values t t))
        ((and (string= package-name "COMMON-LISP") (string= symbol-name "NIL"))
         (values nil t))
        ((string= package-name "KEYWORD")
         (multiple-value-bind (symbol status) (find-symbol symbol-name '#:keyword)
           (if status (values symbol t) (values nil nil))))
        ((package-registered-p registry package-name)
         (let ((package (find-package package-name)))
           (if (and package (string= (package-name package) package-name))
               (multiple-value-bind (symbol status) (find-symbol symbol-name package)
                 (if (eq status :external) (values symbol t) (values nil nil)))
               (values nil nil))))
        (t (values nil nil))))

;;; Floats (VOX-D13)

(defun float-nan-p (float)
  "True if FLOAT is a NaN."
  #+sbcl (sb-ext:float-nan-p float)
  #-sbcl (/= float float))

(defun canonical-nan (float)
  "The one quiet NaN of FLOAT's format, or NIL where this implementation offers no way to make it."
  #+sbcl (etypecase float
           (single-float (sb-kernel:make-single-float #x7FC00000))
           (double-float (sb-kernel:make-double-float #x7FF80000 0)))
  #-sbcl (progn float nil))

;;; Sizes. Until the Spec of the encoding fixes the format (VOX-D23), a value's octets are
;;; estimated as one octet for its type, an LEB128 count or magnitude, and its contents.

(defun leb128-octets (n)
  "The octets of the non-negative integer N in minimal LEB128."
  (max 1 (ceiling (integer-length n) 7)))

(defun utf-8-octets (code)
  "The octets of the code point CODE in UTF-8."
  (cond ((< code #x80) 1)
        ((< code #x800) 2)
        ((< code #x10000) 3)
        (t 4)))

(defun string-utf-8-octets (string)
  "The octets of STRING, of Unicode scalar values only, in UTF-8."
  (loop for char across string sum (utf-8-octets (char-code char))))

(defun magnitude (integer)
  "The magnitude written for INTEGER: itself if it is not negative, and -1 - INTEGER if it is."
  (if (minusp integer) (- -1 integer) integer))

(defun named-octets (string)
  "The estimated octets of a name: its length in octets, then its UTF-8."
  (let ((octets (string-utf-8-octets string)))
    (+ (leb128-octets octets) octets)))

(defun symbol-octets (package-name symbol-name)
  "The estimated octets of the symbol named SYMBOL-NAME in the package named PACKAGE-NAME."
  (cond ((and (string= package-name "COMMON-LISP")
              (or (string= symbol-name "T") (string= symbol-name "NIL")))
         1)
        ((string= package-name "KEYWORD")
         (1+ (named-octets symbol-name)))
        (t (+ 1 (named-octets package-name) (named-octets symbol-name)))))

;;; Checking and copying (VOX-D3, VOX-D4, VOX-D5)

(defun scalar-value-p (char)
  "True if CHAR is a Unicode scalar value: a code point to #x10FFFF, other than a surrogate."
  (let ((code (char-code char)))
    (and (<= code #x10FFFF) (not (<= #xD800 code #xDFFF)))))

(defstruct (walk (:constructor make-walk (profile registry unresolved copyp)))
  "The state of one check of a value against a profile."
  (profile nil :read-only t)
  (registry nil :read-only t)
  (unresolved :refuse :read-only t)
  (copyp nil :read-only t)
  (values 0 :type fixnum)
  (octets 0 :type fixnum)
  (ancestors (make-hash-table :test 'eq) :read-only t))

(defun refuse (type path value &rest initargs)
  "Signal a refusal of TYPE, a subclass of DATUM-ERROR, for VALUE at the reversed PATH."
  (apply #'error type :path (reverse path) :value value initargs))

(defun exceed (walk limit path value)
  "Refuse VALUE at PATH for exceeding the limit of kind LIMIT in WALK's profile."
  (let ((reader (second (find limit *profile-limits* :key #'third))))
    (refuse 'datum-limit-exceeded path value
            :limit limit :maximum (funcall reader (walk-profile walk)))))

(defun charge (walk path value values octets)
  "Count VALUES values and OCTETS octets against WALK's limits, on behalf of VALUE at PATH."
  (let ((profile (walk-profile walk)))
    (when (> (incf (walk-values walk) values) (profile-max-values profile))
      (exceed walk :values path value))
    (when (> (incf (walk-octets walk) octets) (profile-max-octets profile))
      (exceed walk :octets path value))))

(defun enter (walk path value depth)
  "Enter the list or vector VALUE at PATH, enclosed by DEPTH others; return its own depth."
  (let ((depth (1+ depth)))
    (when (> depth (profile-max-depth (walk-profile walk)))
      (exceed walk :depth path value))
    (when (gethash value (walk-ancestors walk))
      (refuse 'datum-cycle path value))
    depth))

(defun check-integer (walk path value integer)
  "Refuse VALUE at PATH if INTEGER, itself or a part of it, exceeds the limit on bits."
  (when (> (integer-length integer) (profile-max-integer-bits (walk-profile walk)))
    (exceed walk :integer-bits path value)))

(defun cross-symbol (walk path value package-name symbol-name)
  "Give the value that a symbol or descriptor VALUE, naming SYMBOL-NAME in PACKAGE-NAME, takes
when it crosses under WALK's registry: the symbol it resolves to, or else a descriptor, or a
refusal if descriptors are not accepted. Without a registry, nothing is resolved."
  (charge walk path value 1 (symbol-octets package-name symbol-name))
  (let ((registry (walk-registry walk)))
    (cond ((null registry)
           (if (and (walk-copyp walk) (symbol-descriptor-p value))
               (make-symbol-descriptor package-name symbol-name)
               value))
          (t (multiple-value-bind (symbol resolved) (resolve-symbol registry package-name
                                                                    symbol-name)
               (cond (resolved (if (walk-copyp walk) symbol value))
                     ((eq (walk-unresolved walk) :descriptor)
                      (if (walk-copyp walk)
                          (make-symbol-descriptor package-name symbol-name)
                          value))
                     (t (refuse 'datum-unresolved-symbol path value
                                :package-name package-name :symbol-name symbol-name))))))))

(defun walk-string (walk path string)
  "Check STRING at PATH; return a simple string of its characters if copying."
  (let ((length (length string))
        (copyp (walk-copyp walk)))
    (when (> length (profile-max-string-length (walk-profile walk)))
      (exceed walk :string-length path string))
    (charge walk path string (max 1 length) 0)
    (let ((copy (when copyp (make-string length)))
          (octets 0))
      (dotimes (index length)
        (let ((char (char string index)))
          (unless (scalar-value-p char)
            (refuse 'datum-outside-profile (cons index path) char))
          (incf octets (utf-8-octets (char-code char)))
          (when copyp (setf (schar copy index) char))))
      (charge walk path string 0 (+ 1 (leb128-octets octets) octets))
      (if copyp copy string))))

(defun walk-list (walk path list depth)
  "Check the proper list LIST at PATH, enclosed by DEPTH lists and vectors; return a fresh list
of the copies of its elements if copying."
  (let ((depth (enter walk path list depth))
        (ancestors (walk-ancestors walk))
        (max-length (profile-max-length (walk-profile walk)))
        (copyp (walk-copyp walk))
        (spine '())
        (head nil)
        (tail nil)
        (count 0))
    (charge walk path list 1 1)
    (loop for cell = list then (cdr cell)
          while (consp cell)
          do (when (gethash cell ancestors)
               (refuse 'datum-cycle (cons count path) cell))
             (setf (gethash cell ancestors) t)
             (push cell spine)
             (when (> (incf count) max-length)
               (exceed walk :length path list))
             (let ((element (walk-value walk (cons (1- count) path) (car cell) depth)))
               (when copyp
                 (let ((new (list element)))
                   (if tail (setf (cdr tail) new) (setf head new))
                   (setf tail new))))
          finally (unless (null cell)
                    (refuse 'datum-outside-profile path list)))
    (dolist (cell spine)
      (remhash cell ancestors))
    (charge walk path list 0 (leb128-octets count))
    (if copyp head list)))

(defun walk-vector (walk path vector depth)
  "Check the general vector VECTOR at PATH, enclosed by DEPTH lists and vectors; return a simple
vector of the copies of its active elements if copying."
  (let ((depth (enter walk path vector depth))
        (length (length vector))
        (copyp (walk-copyp walk)))
    (when (> length (profile-max-length (walk-profile walk)))
      (exceed walk :length path vector))
    (charge walk path vector 1 (1+ (leb128-octets length)))
    (setf (gethash vector (walk-ancestors walk)) t)
    (let ((copy (when copyp (make-array length))))
      (dotimes (index length)
        (let ((element (walk-value walk (cons index path) (aref vector index) depth)))
          (when copyp (setf (svref copy index) element))))
      (remhash vector (walk-ancestors walk))
      (if copyp copy vector))))

(defun walk-float (walk path float)
  "Check FLOAT at PATH; return it, or the canonical NaN of its format if it is a NaN and copying."
  (let ((octets (typecase float
                  (single-float 5)
                  (double-float 9)
                  (t (refuse 'datum-outside-profile path float)))))
    (charge walk path float 1 octets)
    (if (and (walk-copyp walk) (float-nan-p float))
        (or (canonical-nan float)
            (refuse 'datum-outside-profile path float))
        float)))

(defun walk-value (walk path value depth)
  "Check VALUE at PATH, enclosed by DEPTH lists and vectors, against WALK's profile; return its
copy if copying, and VALUE itself if not."
  (typecase value
    (null (charge walk path value 1 1) nil)
    (symbol (let ((package (symbol-package value)))
              (unless package
                (refuse 'datum-outside-profile path value))
              (cross-symbol walk path value (package-name package) (symbol-name value))))
    (integer (check-integer walk path value value)
             (charge walk path value 1 (1+ (leb128-octets (magnitude value))))
             value)
    (ratio (check-integer walk path value (numerator value))
           (check-integer walk path value (denominator value))
           (charge walk path value 1 (+ 1 (leb128-octets (magnitude (numerator value)))
                                        (leb128-octets (denominator value))))
           value)
    (float (walk-float walk path value))
    (character (unless (scalar-value-p value)
                 (refuse 'datum-outside-profile path value))
               (charge walk path value 1 (1+ (utf-8-octets (char-code value))))
               value)
    (string (walk-string walk path value))
    (cons (walk-list walk path value depth))
    (symbol-descriptor
     (let ((package-name (symbol-descriptor-package value))
           (symbol-name (symbol-descriptor-name value)))
       (unless (and (every #'scalar-value-p package-name) (every #'scalar-value-p symbol-name))
         (refuse 'datum-outside-profile path value))
       (cross-symbol walk path value package-name symbol-name)))
    (vector (if (eq t (array-element-type value))
                (walk-vector walk path value depth)
                (refuse 'datum-outside-profile path value)))
    (t (refuse 'datum-outside-profile path value))))

(defun check-unresolved (unresolved)
  (unless (member unresolved '(:refuse :descriptor))
    (error "UNRESOLVED must be :REFUSE or :DESCRIPTOR, not ~s." unresolved)))

(defun check-datum (value &key (profile *datum-profile*) registry (unresolved :refuse))
  "Check VALUE against PROFILE, as a tree within its limits, and return VALUE, or signal a
DATUM-ERROR naming the cause and the path to the offending element (VOX-D3, VOX-D11). Given a
REGISTRY, also check that each symbol resolves in it, or, where UNRESOLVED is :DESCRIPTOR, accept
a symbol that does not (VOX-D5); without one, accept any interned symbol."
  (check-unresolved unresolved)
  (walk-value (make-walk profile registry unresolved nil) '() value 0))

(defun datum-octets (value &key (profile *datum-profile*))
  "The octets VALUE is estimated to occupy when encoded, as the limit on octets counts them,
checking it against PROFILE as CHECK-DATUM does."
  (let ((walk (make-walk profile nil :refuse nil)))
    (walk-value walk '() value 0)
    (walk-octets walk)))

(defun copy-datum (value registry &key (profile *datum-profile*) (unresolved :refuse))
  "Check VALUE against PROFILE as CHECK-DATUM does, and return a copy of it as a tree that shares
no structure with it (VOX-D4): strings as simple strings, general vectors as simple vectors, and
a NaN as the one quiet NaN of its format (VOX-D13). Each symbol, and each symbol descriptor,
crosses under REGISTRY, the receiver's: it becomes the symbol it names if the registry resolves
it, and otherwise a descriptor where UNRESOLVED is :DESCRIPTOR, or a DATUM-UNRESOLVED-SYMBOL
refusal where it is :REFUSE, the default (VOX-D5). Nothing is interned."
  (check-type registry registry)
  (check-unresolved unresolved)
  (walk-value (make-walk profile registry unresolved t) '() value 0))

;;; Equality (VOX-D22)

(defun symbol-names (value)
  "The names of the package and the symbol a symbol or descriptor VALUE names, and true; or NIL,
NIL, and NIL if VALUE is neither, or is an uninterned symbol."
  (cond ((symbol-descriptor-p value)
         (values (symbol-descriptor-package value) (symbol-descriptor-name value) t))
        ((and (symbolp value) (symbol-package value))
         (values (package-name (symbol-package value)) (symbol-name value) t))
        (t (values nil nil nil))))

(defun datum-equal (a b)
  "True if the Datum values A and B are equal (VOX-D22): of the same kind, and for integers and
ratios numerically equal; for floats of the same format and, a NaN being made canonical, the same
bits; for characters the same code point; for strings the same characters; for symbols the same
names of package and symbol, a symbol and its descriptor being one value; and for lists and
vectors of the same length, with equal elements in order."
  (cond ((and (consp a) (consp b))
         (loop for x = a then (cdr x)
               for y = b then (cdr y)
               while (and (consp x) (consp y))
               always (datum-equal (car x) (car y))
               finally (return (and (null x) (null y)))))
        ((or (consp a) (consp b)) nil)
        ((or (symbolp a) (symbol-descriptor-p a))
         (multiple-value-bind (package-a name-a named-a) (symbol-names a)
           (multiple-value-bind (package-b name-b named-b) (symbol-names b)
             (and named-a named-b (string= package-a package-b) (string= name-a name-b)))))
        ((and (stringp a) (stringp b)) (string= a b))
        ((or (stringp a) (stringp b)) nil)
        ((and (vectorp a) (vectorp b))
         (and (= (length a) (length b))
              (every #'datum-equal a b)))
        ((and (integerp a) (integerp b)) (= a b))
        ((and (typep a 'ratio) (typep b 'ratio)) (= a b))
        ((and (floatp a) (floatp b))
         (and (or (and (typep a 'single-float) (typep b 'single-float))
                  (and (typep a 'double-float) (typep b 'double-float)))
              (let ((nan-a (float-nan-p a))
                    (nan-b (float-nan-p b)))
                (if (or nan-a nan-b)
                    (and nan-a nan-b)
                    (eql a b)))))
        ((and (characterp a) (characterp b)) (char= a b))
        (t nil)))
