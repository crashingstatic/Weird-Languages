(ns clojure-course.state-identity-concurrency.ex-10-deadlock-and-fix)

;; One thread moves money from a to b. It holds a and wants b. Another one goes from b to a. It holds
;; b and wants a. Both wait forever.
;;
;; The way out: everybody takes the locks in the same order, no matter which way the money goes. That
;; needs something to sort the accounts by. So each one gets a number when it's made, like the ids of
;; exercise 04. (`System/identityHashCode` looks like a shortcut, but two objects can have the same.)
;;
;; In exercise 06, the transaction did this for you: if two of them get in each other's way, one
;; gives up what it has and starts again. With locks you have to know all of them before you take the
;; first one. That's easy here. It's hard if `transfer` is called by somebody who holds a lock already.

(def ^:private last-id (atom 0))

(defn make-account [initial-balance]
  {:id (swap! last-id inc), :balance (atom initial-balance)})

(defn get-balance [account]
  @(:balance account))

(defn transfer [from to amount]
  (let [[lower higher] (sort-by :id [from to])]
    (locking lower
      (locking higher
        (when (>= (get-balance from) amount)
          (swap! (:balance from) - amount)
          (swap! (:balance to) + amount)
          true)))))
