(ns clojure-course.data-and-abstraction.ex-04-point-2d-abstract)

;; The point is a function that remembers x and y, and answers questions about them. So
;; data can be made of nothing but functions (SICP, section 2.1.3).
;;
;; Replace the whole `fn` with {:x x :y y}, and the rest still works, because a map is a
;; function of its keys. Nobody outside of these three functions could tell.
(defn make-point [x y]
  (fn [coordinate]
    (case coordinate
      :x x
      :y y)))

(defn point-x [p] (p :x))
(defn point-y [p] (p :y))

(defn distance [p1 p2]
  (let [dx (- (point-x p2) (point-x p1))
        dy (- (point-y p2) (point-y p1))]
    (Math/sqrt (+ (* dx dx) (* dy dy)))))
