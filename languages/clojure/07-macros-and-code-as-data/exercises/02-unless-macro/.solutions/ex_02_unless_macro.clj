(ns clojure-course.macros-and-code-as-data.ex-02-unless-macro)

;; A function gets values, so somebody has evaluated both answers before it starts. A macro gets the
;; code of both, and can leave one out.
(defmacro unless [condition then else]
  `(if ~condition ~else ~then))
