(ns clojure-course.state-identity-concurrency.ex-06-bank-transfer)

(defn make-account [initial-balance]
  (ref initial-balance))

(defn get-balance [account]
  @account)

;; The check and both updates happen together or not at all. There are no locks to take, and no order
;; to think about. If two transactions get in each other's way, one of them runs again.
(defn transfer [from to amount]
  (dosync
    (if (>= @from amount)
      (do
        (alter from - amount)
        (alter to + amount)
        true)
      false)))

;; Reading needs a transaction too. Without one, a transfer can happen between reading one account and
;; reading the next, and its money is counted twice or not at all. `map` is lazy, but `reduce` uses it
;; up before the transaction ends.
(defn total-balance [accounts]
  (dosync (reduce + 0 (map deref accounts))))
