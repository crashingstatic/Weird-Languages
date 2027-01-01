(ns clojure-course.state-identity-concurrency.ex-05-bank-account)

(defn make-account [initial-balance]
  (atom initial-balance))

(defn get-balance [account]
  @account)

(defn deposit [account amount]
  (swap! account + amount))

;; The decision is inside the function that `swap-vals!` runs, so nothing can come between it and the
;; update. And the answer comes from the balance that this very call found. The new balance alone
;; doesn't tell: 70 may be what's left after paying 30, or what was there all along.
(defn withdraw [account amount]
  (let [[before _after] (swap-vals! account #(if (>= % amount) (- % amount) %))]
    (>= before amount)))

;; The same with `compare-and-set!`, which is what `swap!` itself is made of. It puts the new value in
;; only if the atom still holds the one that you looked at. If not, somebody was faster: look again.
(comment
  (defn withdraw [account amount]
    (loop []
      (let [balance @account]
        (cond
          (< balance amount) false
          (compare-and-set! account balance (- balance amount)) true
          :else (recur))))))
