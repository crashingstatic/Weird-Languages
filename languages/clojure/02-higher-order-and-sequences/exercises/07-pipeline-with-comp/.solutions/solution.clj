(ns clojure-course.higher-order-seqs.ex-07-pipeline-with-comp)

;; Read it from the bottom up. Each line is a function from a list to the next list, and
;; the customers are never mentioned. The same pattern builds the predicate: take the
;; region, then compare it.
;;
;; If you have the customers at hand, most Clojure programmers would write
;;   (->> customers (filter in-region?) (filter :active) (mapcat :orders) ...)
;; which reads from top to bottom. comp is for when the pipeline itself is the value.
(defn active-order-total
  [region]
  (comp (partial reduce + 0)
        (partial map :total)
        (partial mapcat :orders)
        (partial filter :active)
        (partial filter (comp (partial = region) :region))))
