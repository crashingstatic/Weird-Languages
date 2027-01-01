(ns clojure-course.higher-order-seqs.ex-05-my-filter)

;; The result so far is a collection, and most steps hand it on or add one element. A
;; vector grows at the end, so the order stays. Starting from () would reverse it.
(defn my-filter
  [pred coll]
  (reduce (fn [kept x]
            (if (pred x) (conj kept x) kept))
          []
          coll))
