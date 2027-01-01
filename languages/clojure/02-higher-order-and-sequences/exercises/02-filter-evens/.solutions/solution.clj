(ns clojure-course.higher-order-seqs.ex-02-filter-evens)

(defn evens-only
  [xs]
  (filter even? xs))

;; filter doesn't need true or false, only something that counts as one of them. So each
;; element can answer for itself. Only nil and false count as false. 0, "" and [] don't.
(defn truthy-only
  [xs]
  (filter identity xs))
