(ns clojure-course.polymorphism-and-protocols.ex-09-tagged-arithmetic)

;; SICP 2.4.3, without `defmulti`.

(defn attach-tag [tag datum]
  (throw (ex-info "not implemented" {})))

(defn type-tag [tagged]
  (throw (ex-info "not implemented" {})))

(defn contents [tagged]
  (throw (ex-info "not implemented" {})))

(defn install
  "A table like the given one that also knows f, for the operation op on arguments with these tags."
  [table op tags f]
  (throw (ex-info "not implemented" {})))

(defn apply-generic
  "Calls the implementation that fits op and the tags of the arguments, with their contents."
  [table op & args]
  (throw (ex-info "not implemented" {})))

;; A table that can :add integers and rationals, in all four combinations.
(def arithmetic {})
