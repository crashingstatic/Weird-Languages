(ns clojure-course.state-identity-concurrency.ex-08-thread-safe-queue)

;; A queue is one atom. What it holds is up to you.

(defn make-queue []
  (throw (ex-info "not implemented" {})))

(defn enqueue
  "Adds the item to the back, and returns at once."
  [q item]
  (throw (ex-info "not implemented" {})))

(defn dequeue
  "Takes the front item and returns it. If there's none, waits until somebody adds one."
  [q]
  (throw (ex-info "not implemented" {})))

(defn queue-size
  "How many items nobody has taken yet."
  [q]
  (throw (ex-info "not implemented" {})))
