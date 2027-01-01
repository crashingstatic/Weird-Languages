(ns clojure-course.state-identity-concurrency.ex-02-ref-balance)

(defn make-account [initial-balance]
  (ref initial-balance))

;; A ref only changes inside a transaction. For a single ref that looks like extra work, because an
;; atom does the same with less. It pays off in exercise 06, with two of them.
(defn deposit [account amount]
  (dosync
   (alter account + amount)))

(defn get-balance [account]
  @account)
