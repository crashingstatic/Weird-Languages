(ns clojure-course.higher-order-seqs.ex-03-reduce-sum)

(defn sum-all
  [xs]
  (reduce + 0 xs))

;; The first argument is the result so far, the second is the element. Counting doesn't
;; look at the element, and _ is the usual name for an argument that isn't used.
(defn count-all
  [xs]
  (reduce (fn [n _] (inc n)) 0 xs))
