(ns clojure-course.state-identity-concurrency.ex-04-thread-safe-counter)

(defn make-counter
  "A new counter. It hasn't given out any number yet."
  []
  (throw (ex-info "not implemented" {})))

(defn get-count
  "The last number that was given out, 0 at first."
  [counter]
  (throw (ex-info "not implemented" {})))

(defn next-id!
  "The next number: 1, then 2, and so on. Nobody else ever gets the same one."
  [counter]
  (throw (ex-info "not implemented" {})))

(defn take-ids!
  "The next n numbers, in order. Nobody else ever gets one of them."
  [counter n]
  (throw (ex-info "not implemented" {})))
