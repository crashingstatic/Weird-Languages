(ns clojure-course.state-identity-concurrency.ex-01-atom-counter)

(defn make-counter []
  (atom 0))

(defn increment [counter]
  (swap! counter inc))

(defn get-count [counter]
  @counter)

;; No `if`, and no look at the old value first. `max` is an ordinary function that knows nothing
;; about atoms, and that's all `swap!` needs: a function from the old value to the new one.
(defn record-high! [best n]
  (swap! best max n))
