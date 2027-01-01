(ns clojure-course.functional-foundations.ex-05-newton-sqrt)

;; This one works like the one in SICP, and it has a problem. See PROBLEM.md.
(defn good-enough?
  "Is guess close enough to the square root of n to stop?"
  [guess n]
  (< (Math/abs (- (* guess guess) n)) 0.00001))

(defn improve
  "Returns a better guess."
  [guess n]
  (throw (ex-info "not implemented" {})))

(defn sqrt
  "Compute the square root of n using Newton's method."
  [n]
  (throw (ex-info "not implemented" {})))
