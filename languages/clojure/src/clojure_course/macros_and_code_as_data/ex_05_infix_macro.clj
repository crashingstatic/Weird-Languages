(ns clojure-course.macros-and-code-as-data.ex-05-infix-macro)

;; Ordinary arithmetic, such as (infix 1 + 2 * 3). `*` and `/` come first, then `+` and `-`, then the
;; comparisons. On the same level, it goes from left to right.
(defmacro infix [& form]
  nil)
