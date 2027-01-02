(ns clojure-course.macros-and-code-as-data.ex-03-when-positive)

;; TASK: Fill in the ___.
;; (when-positive [n expr] body...) runs the body if the value of expr is positive. The body can use n
;; for that value. Otherwise the answer is nil.

(def ^:private ___ nil)

(defmacro when-positive [[sym expr] & body]
  ___)
