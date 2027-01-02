(ns clojure-course.macros-and-code-as-data.ex-07-cond-thread)

;; (my-cond-> value test form test form ...) passes the value through each form whose test is true, as
;; its second element. Like clojure.core/cond->, and without using it.
(defmacro my-cond-> [value & clauses]
  nil)
