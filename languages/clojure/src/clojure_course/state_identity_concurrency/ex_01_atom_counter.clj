(ns clojure-course.state-identity-concurrency.ex-01-atom-counter)

;; TASK: Fill in each ___.
;; - `make-counter`: a new counter, at 0
;; - `increment`: adds 1
;; - `get-count`: the current value
;; - `record-high!`: afterwards `best` holds the larger of its old value and n

(def ^:private ___ nil)

(defn make-counter []
  (atom ___))

(defn increment [counter]
  ___)

(defn get-count [counter]
  ___)

(defn record-high! [best n]
  (swap! best ___ n))
