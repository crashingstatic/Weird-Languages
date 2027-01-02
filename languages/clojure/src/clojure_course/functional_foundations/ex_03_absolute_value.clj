(ns clojure-course.functional-foundations.ex-03-absolute-value)

;; Replace every `___`.

(def ^:private ___ nil) ;; placeholder — do not modify this line

;; This one is finished. It shows `cond`, which takes the first test that holds.
(defn sign [n]
  (cond
    (neg? n)  -1
    (zero? n) 0
    :else     1))

;; TASK: Return the absolute value of `n`.
(defn my-abs [n]
  (if (___ n)
    ___
    n))

;; TASK: Return a + |b|, without working out |b|.
;; The blank is where the function goes.
(defn plus-abs [a b]
  (___ a b))

;; TASK: Limit `n` to the range [lo, hi], without `if` or `cond`.
(defn clamp [n lo hi]
  ___)
