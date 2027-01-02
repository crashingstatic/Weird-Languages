(ns clojure-course.state-identity-concurrency.ex-10-deadlock-and-fix)

;; This code runs, and then it hangs. Find out why, and repair it. Keep the locks.

(defn make-account [initial-balance]
  (atom initial-balance))

(defn get-balance [account]
  @account)

(defn transfer [from to amount]
  (locking from
    (locking to
      (when (>= @from amount)
        (swap! from - amount)
        (swap! to + amount)
        true))))
