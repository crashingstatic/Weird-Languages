(ns clojure-course.functional-foundations.ex-03-absolute-value)

(defn sign [n]
  (cond
    (neg? n)  -1
    (zero? n) 0
    :else     1))

(defn my-abs [n]
  (if (neg? n)
    (- n)
    n))

;; An `if` is an expression, and + and - are values. So an `if` can choose the function
;; itself (SICP, exercise 1.4).
(defn plus-abs [a b]
  ((if (neg? b) - +) a b))

(defn clamp [n lo hi]
  (max lo (min n hi)))
