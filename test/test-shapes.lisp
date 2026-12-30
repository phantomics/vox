;;;; test/test-shapes.lisp — The shape language (VOX-D21).
;;;;
;;;; Pure unit tests — no threads, no I/O. Each mismatch is tested for its reason and for the
;;;; keys and indices leading to it.

(in-package #:vox-tests)
(in-suite shapes)

(defparameter *quote-shape*
  '(:plist ((:symbol :type :string :required t :doc "The instrument's ticker.")
            (:venue :type (:member :nyse :lse))
            (:tags :type (:list (:or :keyword :descriptor)))))
  "A plist shape of a required string, an enumerated keyword, and a list of keywords or
descriptors.")

;;; Well-formed shapes

(def-test well-formed-shapes-are-accepted ()
  "Each atomic type, each compound type, and nested plist shapes with every field option are
well formed, and CHECK-SHAPE returns them."
  (dolist (shape (list :integer :ratio :rational :single-float :double-float :float :number
                       :character :string :keyword :symbol :descriptor :boolean :null :any
                       '(:list :integer) '(:vector (:or :string :null)) '(:member 1 :two "three")
                       '(:plist ()) '(:plist () :open t) *quote-shape*
                       '(:list (:plist ((:at :type :integer)) :open nil))))
    (is (eq shape (check-shape shape)))))

(def-test malformed-shapes-are-refused ()
  "A shape that is not a type expression of the language, or a plist shape with malformed fields
or options, signals INVALID-SHAPE."
  (dolist (shape '(:integr "string" 42 (:list) (:list :integer :string) (:or) (:member)
                   (:tuple :integer) (:plist) (:plist ((:a :type :wrong)))
                   (:plist ((:a :required :yes))) (:plist ((:a :doc 3)))
                   (:plist ((:a :colour :red))) (:plist ((:a :type :string :type :integer)))
                   (:plist ((:a) (:a))) (:plist (("a" :type :string))) (:plist ((:a :type)))
                   (:plist () :open :sometimes) (:plist () :closed t)))
    (assert-that (shape-invalidity (check-shape shape))
                 (instance-of 'invalid-shape))))

(def-test a-shape-is-datum ()
  "A shape that is not Datum, such as one holding a function, is not well formed."
  (assert-that (shape-invalidity (check-shape (list :member #'car)))
               (instance-of 'invalid-shape)))

(def-test only-a-shape-naming-descriptor-accepts-descriptors ()
  "A shape accepts descriptors where it names :descriptor, at any depth, and not otherwise;
:any does not count, nor :descriptor as a value of :member."
  (is-true (shape-accepts-descriptors-p *quote-shape*))
  (is-true (shape-accepts-descriptors-p '(:vector (:list :descriptor))))
  (is-false (shape-accepts-descriptors-p '(:plist ((:a :type :any)))))
  (is-false (shape-accepts-descriptors-p '(:member :descriptor)))
  (is-false (shape-accepts-descriptors-p nil)))

;;; Atomic types

(def-test atomic-types-match-their-kinds ()
  "Each atomic type matches values of its kind and refuses others with the reason :type."
  (loop for (type good bad) in `((:integer ,(expt 2 80) 1/2) (:ratio 1/2 1) (:rational 1 1.0)
                                 (:single-float 1.0f0 1.0d0) (:double-float 1.0d0 1.0f0)
                                 (:float 1.0d0 1) (:number 1/3 #\1) (:character #\a "a")
                                 (:string "a" #\a) (:keyword :a t) (:boolean nil 0)
                                 (:null nil :nil)
                                 (:descriptor ,(make-symbol-descriptor "P" "S") :s))
        do (is (eql good (match-shape good type)))
           (assert-that (mismatch-of (match-shape bad type))
                        (instance-of 'shape-mismatch
                                     (has-accessors 'shape-mismatch-reason :type
                                                    'shape-mismatch-expected type
                                                    'shape-mismatch-path '())))))

(def-test the-symbol-type-accepts-keywords-t-and-nil ()
  ":symbol accepts any resolved symbol, keywords, T, and NIL among them, but not a descriptor."
  (dolist (symbol (list 'vox-tests-registered:exported :key t nil))
    (is (eq symbol (match-shape symbol :symbol))))
  (assert-that (mismatch-of (match-shape (make-symbol-descriptor "P" "S") :symbol))
               (instance-of 'shape-mismatch)))

(def-test the-keyword-type-refuses-other-symbols ()
  ":keyword refuses a symbol that is not a keyword, T and NIL among them."
  (dolist (symbol (list 'vox-tests-registered:exported t nil))
    (assert-that (mismatch-of (match-shape symbol :keyword))
                 (instance-of 'shape-mismatch))))

(def-test any-accepts-every-datum-but-a-descriptor ()
  ":any accepts any Datum, and refuses a descriptor at any depth, naming its path."
  (is (equal '(1 "two" (:three)) (match-shape '(1 "two" (:three)) :any)))
  (let ((descriptor (make-symbol-descriptor "P" "S")))
    (assert-that (mismatch-of (match-shape descriptor :any))
                 (instance-of 'shape-mismatch (has-accessors 'shape-mismatch-path '())))
    (assert-that (mismatch-of (match-shape (list 1 (vector 2 descriptor)) :any))
                 (instance-of 'shape-mismatch (has-accessors 'shape-mismatch-path '(1 1))))))

;;; Compound types

(def-test lists-and-vectors-match-each-element ()
  "(:list T) and (:vector T) match a list and a vector whose every element is of T, and name the
index of the first that is not."
  (is (equal '(1 2 3) (match-shape '(1 2 3) '(:list :integer))))
  (is (null (match-shape nil '(:list :integer))))
  (is (equalp #(1 2) (match-shape (vector 1 2) '(:vector :integer))))
  (assert-that (mismatch-of (match-shape '(1 "two" 3) '(:list :integer)))
               (instance-of 'shape-mismatch (has-accessors 'shape-mismatch-path '(1)
                                                           'shape-mismatch-reason :type)))
  (assert-that (mismatch-of (match-shape (vector 1 2) '(:list :integer)))
               (instance-of 'shape-mismatch (has-accessors 'shape-mismatch-path '()
                                                           'shape-mismatch-expected
                                                           '(:list :integer))))
  (assert-that (mismatch-of (match-shape "12" '(:vector :character)))
               (instance-of 'shape-mismatch)))

(def-test or-matches-any-alternative ()
  "(:or T ...) matches a value of any of its types, and refuses one of none."
  (is (equal "a" (match-shape "a" '(:or :string :null))))
  (is (null (match-shape nil '(:or :string :null))))
  (assert-that (mismatch-of (match-shape 1 '(:or :string :null)))
               (instance-of 'shape-mismatch
                            (has-accessors 'shape-mismatch-expected '(:or :string :null)))))

(def-test member-compares-by-datum-equality ()
  "(:member value ...) matches a value Datum-equal to one of its values, so 3 matches 3 and not
3.0, and a string matches an equal string."
  (is (= 3 (match-shape 3 '(:member 3 "three"))))
  (is (equal "three" (match-shape (copy-seq "three") '(:member 3 "three"))))
  (assert-that (mismatch-of (match-shape 3.0 '(:member 3 "three")))
               (instance-of 'shape-mismatch)))

;;; Plist shapes

(def-test a-plist-matches-its-fields-in-any-order ()
  "A plist matching its shape is returned, whatever the order of its keys, and an optional key
may be absent."
  (is (equal '(:venue :lse :symbol "ACME") (match-shape '(:venue :lse :symbol "ACME")
                                                        *quote-shape*)))
  (is (equal '(:symbol "ACME") (match-shape '(:symbol "ACME") *quote-shape*))))

(def-test a-required-key-must-be-present ()
  "A plist lacking a required key is refused with the reason :missing, at the key's path."
  (assert-that (mismatch-of (match-shape '(:venue :lse) *quote-shape*))
               (instance-of 'shape-mismatch (has-accessors 'shape-mismatch-reason :missing
                                                           'shape-mismatch-path '(:symbol)
                                                           'shape-mismatch-expected :string))))

(def-test a-closed-shape-refuses-a-key-it-does-not-name ()
  "A closed shape, the default, refuses a key it does not name with the reason :unexpected, before
it finds a required key missing; an open shape passes the key through."
  (assert-that (mismatch-of (match-shape '(:symbl "ACME") *quote-shape*))
               (instance-of 'shape-mismatch (has-accessors 'shape-mismatch-reason :unexpected
                                                           'shape-mismatch-path '(:symbl))))
  (is (equal '(:a 1 :extra 2) (match-shape '(:a 1 :extra 2)
                                           '(:plist ((:a :type :integer)) :open t)))))

(def-test a-malformed-plist-is-refused ()
  "A list of odd length, a key that is not a keyword, and a key given twice are refused with the
reason :malformed."
  (loop for (value path) in '(((:symbol "A" :venue) ()) (("symbol" "A") (0))
                              ((:symbol "A" :symbol "B") (:symbol)))
        do (assert-that (mismatch-of (match-shape value *quote-shape*))
                        (instance-of 'shape-mismatch
                                     (has-accessors 'shape-mismatch-reason :malformed
                                                    'shape-mismatch-path path))))
  (assert-that (mismatch-of (match-shape "not a plist" *quote-shape*))
               (instance-of 'shape-mismatch (has-accessors 'shape-mismatch-reason :type
                                                           'shape-mismatch-expected :plist))))

(def-test an-absent-key-differs-from-nil ()
  "A key whose value is NIL is present, and NIL must be of its type; an absent key is not
checked."
  (assert-that (mismatch-of (match-shape '(:symbol nil) *quote-shape*))
               (instance-of 'shape-mismatch (has-accessors 'shape-mismatch-reason :type
                                                           'shape-mismatch-path '(:symbol))))
  (is (equal '(:a nil) (match-shape '(:a nil) '(:plist ((:a :type (:or :string :null))))))))

(def-test a-mismatch-names-the-keys-and-indices-leading-to-it ()
  "A mismatch within nested plists and lists names the path of keys and indices to it."
  (let ((shape '(:plist ((:orders :type (:list (:plist ((:price :type :rational)))))))))
    (assert-that (mismatch-of (match-shape '(:orders ((:price 1) (:price 2) (:price "3")))
                                           shape))
                 (instance-of 'shape-mismatch
                              (has-accessors 'shape-mismatch-path '(:orders 2 :price)))))
  (assert-that (mismatch-of (match-shape (list :symbol "A" :tags (list :a "b")) *quote-shape*))
               (instance-of 'shape-mismatch (has-accessors 'shape-mismatch-path '(:tags 1)))))

(def-test any-type-may-be-a-whole-shape ()
  "A shape need not be a plist: any type may be the whole of one."
  (is (equal "text" (match-shape "text" :string)))
  (is (equal '(1 2) (match-shape '(1 2) '(:list :integer))))
  (assert-that (mismatch-of (match-shape :text :string))
               (instance-of 'shape-mismatch)))
