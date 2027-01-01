(ns clojure-course.state-identity-concurrency.ex-05-bank-account)

;; A bank account is an atom that holds the balance. It's never below 0.

(defn make-account [initial-balance]
  (throw (ex-info "not implemented" {})))

(defn get-balance [account]
  (throw (ex-info "not implemented" {})))

(defn deposit [account amount]
  (throw (ex-info "not implemented" {})))

(defn withdraw
  "Takes the amount off and gives true. Gives false, and changes nothing, if there isn't enough."
  [account amount]
  (throw (ex-info "not implemented" {})))
