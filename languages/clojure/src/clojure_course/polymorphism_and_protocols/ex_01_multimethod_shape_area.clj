(ns clojure-course.polymorphism-and-protocols.ex-01-multimethod-shape-area)

;; TASK: Fill in each ___.
;; - What does `area` look at to choose a method?
;; - Add the method for triangles. They have a :base and a :height.

(def ^:private ___ nil)

(defmulti area ___)

(defmethod area :circle [{:keys [radius]}]
  (* Math/PI radius radius))

(defmethod area :rectangle [{:keys [width height]}]
  (* width height))

(defmethod area ___ [___]
  ___)
