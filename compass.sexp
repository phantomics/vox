;;; compass.sexp — Compass project manifest
;;;
;;; Written by compass init. Read with a restricted reader: strings, integers,
;;; keywords, and lists only. Other keys, such as :commands, may be added by
;;; hand (Compass §5, §22).

(:namespaces ("VOX")
 :doc-directory "doc/"
 :federation ((:namespace "COMPASS" :path "../compass")
              (:namespace "ORIGIN" :path "../origin")
              (:namespace "STACKS" :path "../stacks")
              (:namespace "SEED" :path "../seed")
              (:namespace "SPECOPS" :path "../specops"))
 :stewards ((:namespace "VOX" :steward "Andrew Sengul" :approval :solo)))
