(ns clojure-course.state-identity-concurrency.ex-04-thread-safe-counter)

(defn make-counter []
  (atom 0))

(defn get-count [counter]
  @counter)

;; `swap!` returns the value that *this* call put in. Reading `@counter` afterwards is a second look,
;; and another thread may have been there in between.
(defn next-id! [counter]
  (swap! counter inc))

;; The same again: everything is worked out from the one answer that `swap!` gave. Reading the atom
;; first, to see where the block starts, has the same gap on the other side.
(defn take-ids! [counter n]
  (let [end (swap! counter + n)]
    (range (- (inc end) n) (inc end))))
