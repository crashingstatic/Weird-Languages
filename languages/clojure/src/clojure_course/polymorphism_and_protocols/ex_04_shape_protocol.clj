(ns clojure-course.polymorphism-and-protocols.ex-04-shape-protocol)

(defprotocol Shape
  (area [this])
  (perimeter [this]))

(defrecord Circle [radius]
  Shape
  (area [this] (throw (ex-info "not implemented" {})))
  (perimeter [this] (throw (ex-info "not implemented" {}))))

(defrecord Rectangle [width height]
  Shape
  (area [this] (throw (ex-info "not implemented" {})))
  (perimeter [this] (throw (ex-info "not implemented" {}))))

(defn make-composite
  "A Shape that is all the given shapes together."
  [shapes]
  (throw (ex-info "not implemented" {})))

(defn scale
  "A Shape like the given one, with every length multiplied by factor."
  [shape factor]
  (throw (ex-info "not implemented" {})))
