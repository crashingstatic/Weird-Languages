(ns clojure-course.macros-and-code-as-data.ex-01-quote-and-unquote)

(defn quoted-symbol []
  'hello)

;; The backquote writes `inc` as `clojure.core/inc`. So the code still means the same `inc` in a file
;; that has an `inc` of its own.
(defn make-inc-form [x]
  `(inc ~x))

(defn make-sum-form [args]
  `(+ ~@args))

;; Vectors are templates, too. And these are ordinary functions on ordinary lists: a macro is nothing
;; more than such a function that the compiler calls.
(defn make-let-form [sym value body]
  `(let [~sym ~value] ~body))
