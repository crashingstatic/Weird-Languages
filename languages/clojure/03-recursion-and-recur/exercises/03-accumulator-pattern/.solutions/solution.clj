(ns clojure-course.recursion-and-recur.ex-03-accumulator-pattern)

;; acc is always the number that the digits so far spell. One more digit moves them all
;; one place to the left. This is Horner's method.
;;
;; The recursive version has to ask how many digits are left, to know whether the 4 in
;; 402 is worth 4, 40 or 400. The accumulator never needs to know.
(defn digits->number [digits]
  (loop [remaining digits
         acc       0]
    (if (empty? remaining)
      acc
      (recur (rest remaining) (+ (* 10 acc) (first remaining))))))
