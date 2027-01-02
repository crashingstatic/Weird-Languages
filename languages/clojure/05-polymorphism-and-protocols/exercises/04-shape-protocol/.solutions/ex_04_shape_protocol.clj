(ns clojure-course.polymorphism-and-protocols.ex-04-shape-protocol)

(defprotocol Shape
  (area [this])
  (perimeter [this]))

(defrecord Circle [radius]
  Shape
  (area [this] (* Math/PI radius radius))
  (perimeter [this] (* 2 Math/PI radius)))

(defrecord Rectangle [width height]
  Shape
  (area [this] (* width height))
  (perimeter [this] (* 2 (+ width height))))

(defn make-composite [shapes]
  (reify Shape
    (area [this] (reduce + 0 (map area shapes)))
    (perimeter [this] (reduce + 0 (map perimeter shapes)))))

;; It never asks what the shape is. It only asks for its area and its perimeter, and those are the two
;; things that every shape can do. That's why it also scales composites, and shapes that were already
;; scaled. An area is a length times a length, so the factor counts twice there.
(defn scale [shape factor]
  (reify Shape
    (area [this] (* factor factor (area shape)))
    (perimeter [this] (* factor (perimeter shape)))))
