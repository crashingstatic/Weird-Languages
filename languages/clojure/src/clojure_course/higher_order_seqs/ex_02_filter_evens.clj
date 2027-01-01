(ns clojure-course.higher-order-seqs.ex-02-filter-evens)

(def ^:private ___ nil) ;; placeholder — do not modify this line

;; TASK: Keep the even numbers.
(defn evens-only
  [xs]
  (filter ___ xs))

;; TASK: Keep everything that counts as true. The blank is one function that comes
;; with Clojure, and its name doesn't end in `?`.
(defn truthy-only
  [xs]
  (filter ___ xs))
