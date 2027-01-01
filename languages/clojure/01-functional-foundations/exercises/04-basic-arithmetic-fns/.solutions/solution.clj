(ns clojure-course.functional-foundations.ex-04-basic-arithmetic-fns)

(defn square [n]
  (* n n))

(defn average [a b]
  (/ (+ a b) 2.0))

;; Composing square inside distance-2d — functions as building blocks.
(defn distance-2d [x1 y1 x2 y2]
  (Math/sqrt (+ (square (- x2 x1))
                (square (- y2 y1)))))

;; SICP, exercise 1.3. Nothing has to find the two largest. Add up all three, and take
;; away the one that doesn't belong. Equal numbers need no special case.
(defn two-largest-squared [a b c]
  (- (+ (square a) (square b) (square c))
     (square (min a b c))))
