(ns clojure-course.macros-and-code-as-data.ex-03-when-positive)

;; `expr` is code, not a value. Wherever it stands in the template, it runs again. So it stands there
;; once, in a `let`, and everything else uses the name.
(defmacro when-positive [[sym expr] & body]
  `(let [~sym ~expr]
     (when (pos? ~sym)
       ~@body)))
