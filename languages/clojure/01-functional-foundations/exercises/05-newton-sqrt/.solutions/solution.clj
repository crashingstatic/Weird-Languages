(ns clojure-course.functional-foundations.ex-05-newton-sqrt)

;; How close is close depends on n. 0.00001 is a lot next to 0.000001. And next to
;; 10000000000000 it's less than the distance from one double to the next, so the guess
;; never gets there (SICP, exercise 1.7).
(defn good-enough? [guess n]
  (< (Math/abs (- (* guess guess) n)) (* 0.00001 n)))

(defn improve [guess n]
  (/ (+ guess (/ n guess)) 2.0))

;; The loop is a function that calls itself with a better guess.
(defn- sqrt-iter [guess n]
  (if (good-enough? guess n)
    guess
    (sqrt-iter (improve guess n) n)))

(defn sqrt [n]
  (sqrt-iter 1.0 n))
