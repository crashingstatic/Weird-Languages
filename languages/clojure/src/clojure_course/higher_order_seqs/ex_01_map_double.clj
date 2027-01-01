(ns clojure-course.higher-order-seqs.ex-01-map-double)

(def ^:private ___ nil) ;; placeholder — do not modify this line

;; TASK: Double every element.
(defn double-all
  [xs]
  (map ___ xs))

;; TASK: How much does each element differ from the one before it?
;; [1 4 9 16] gives (3 5 7).
(defn deltas
  [xs]
  (map - ___ ___))
