(ns clojure-course.state-identity-concurrency.ex-06-bank-transfer)

;; Money never disappears and never appears, not even for a moment.

(defn make-account [initial-balance]
  (throw (ex-info "not implemented" {})))

(defn get-balance [account]
  (throw (ex-info "not implemented" {})))

(defn transfer
  "Moves the amount and gives true. Gives false, and changes nothing, if there isn't enough."
  [from to amount]
  (throw (ex-info "not implemented" {})))

(defn total-balance
  "The sum of all balances, as it was at one single moment."
  [accounts]
  (throw (ex-info "not implemented" {})))
