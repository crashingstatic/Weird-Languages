(ns clojure-course.higher-order-seqs.ex-01-map-double)

(defn double-all
  [xs]
  (map #(* % 2) xs))

;; A loop would look at xs[i] and xs[i + 1]. Here it's the list, and the same list one
;; step further on. map stops when the shorter one ends, so nothing runs past the end.
(defn deltas
  [xs]
  (map - (rest xs) xs))
