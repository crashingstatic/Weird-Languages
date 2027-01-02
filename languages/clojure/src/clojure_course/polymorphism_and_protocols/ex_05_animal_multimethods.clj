(ns clojure-course.polymorphism-and-protocols.ex-05-animal-multimethods)

;; TASK: Build the tree of species with `derive`. Then turn `sound` and `locomotion` into
;; multimethods, and write `describe`. The sounds are in PROBLEM.md.

(defn sound [animal]
  (throw (ex-info "not implemented" {})))

(defn locomotion [animal]
  (throw (ex-info "not implemented" {})))

(defn describe [animal]
  (throw (ex-info "not implemented" {})))
