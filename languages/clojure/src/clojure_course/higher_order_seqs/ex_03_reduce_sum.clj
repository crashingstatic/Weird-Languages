(ns clojure-course.higher-order-seqs.ex-03-reduce-sum)

(def ^:private ___ nil) ;; placeholder — do not modify this line

;; TASK: Add up all the numbers.
(defn sum-all
  [xs]
  (reduce + ___ xs))

;; TASK: How many elements are there?
(defn count-all
  [xs]
  (reduce ___ 0 xs))
