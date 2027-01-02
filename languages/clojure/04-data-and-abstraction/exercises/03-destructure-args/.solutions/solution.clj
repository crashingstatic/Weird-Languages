(ns clojure-course.data-and-abstraction.ex-03-destructure-args)

(defn full-name [{:keys [first last]}]
  (str first " " last))

;; In a destructuring map, the new name is on the left and the key on the right. And
;; where a name can stand, another pattern can, so the argument list has the same shape as
;; the data. {:keys [first last]} is short for {first :first, last :last}.
(defn midpoint [{[x1 y1] :from, [x2 y2] :to}]
  [(/ (+ x1 x2) 2.0)
   (/ (+ y1 y2) 2.0)])
