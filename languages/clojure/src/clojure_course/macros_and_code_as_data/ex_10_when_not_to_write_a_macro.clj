(ns clojure-course.macros-and-code-as-data.ex-10-when-not-to-write-a-macro)

;; --- PROVIDED: the macro. Leave it as it is. ---
(defmacro apply-transforms-macro [val transforms]
  `(-> ~val ~@transforms))

;; (a) The same as a function.
(defn apply-transforms [val transforms]
  (throw (ex-info "not implemented" {})))

;; (b) Arguments for which (a) is right and the macro isn't. These aren't an answer.
(def failing-args
  '(1 [inc inc]))

;; (c) Why is the macro the wrong tool here?
