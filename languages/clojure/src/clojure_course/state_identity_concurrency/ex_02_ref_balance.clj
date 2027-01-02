(ns clojure-course.state-identity-concurrency.ex-02-ref-balance)

;; TASK: Fill in each ___, and repair `deposit`.

(def ^:private ___ nil)

(defn make-account [initial-balance]
  (ref ___))

;; `alter` is to a ref what `swap!` is to an atom. So why doesn't this work?
(defn deposit [account amount]
  (alter account + amount))

(defn get-balance [account]
  ___)
