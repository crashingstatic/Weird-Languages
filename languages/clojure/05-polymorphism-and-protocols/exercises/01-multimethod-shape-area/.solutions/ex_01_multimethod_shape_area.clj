(ns clojure-course.polymorphism-and-protocols.ex-01-multimethod-shape-area)

;; A keyword is a function that looks itself up in a map. So it's also a dispatch function. Any other
;; function of the arguments would do.
(defmulti area :shape)

(defmethod area :circle [{:keys [radius]}]
  (* Math/PI radius radius))

(defmethod area :rectangle [{:keys [width height]}]
  (* width height))

(defmethod area :triangle [{:keys [base height]}]
  (* 0.5 base height))
