(ns clojure-course.state-identity-concurrency.ex-06-bank-transfer-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.state-identity-concurrency.ex-06-bank-transfer :as sut]))

(use-fixtures :each (timeout-after 30000))

(defn- totals-during
  "Run each thunk on its own thread. Until they all finish, keep asking for the
   total balance. Returns the set of every total seen, including the final one."
  [accounts thunks]
  (let [start    (promise)
        futures  (mapv (fn [thunk] (future @start (thunk))) thunks)
        deadline (+ (System/currentTimeMillis) 10000)]
    (deliver start true)
    (loop [seen #{}]
      (when (> (System/currentTimeMillis) deadline)
        (throw (ex-info "transfers never finished" {:totals-seen seen})))
      (if (every? realized? futures)
        (do (run! deref futures)            ; rethrow anything a transfer threw
            (conj seen (sut/total-balance accounts)))
        (recur (conj seen (sut/total-balance accounts)))))))

(deftest basic-transfer-test
  (testing "successful transfer"
    (let [a (sut/make-account 100)
          b (sut/make-account 50)]
      (is (true? (sut/transfer a b 30)))
      (is (= 70 (sut/get-balance a)))
      (is (= 80 (sut/get-balance b)))))
  (testing "rejected transfer — insufficient funds"
    (let [a (sut/make-account 10)
          b (sut/make-account 50)]
      (is (false? (sut/transfer a b 20)))
      (is (= 10 (sut/get-balance a)))
      (is (= 50 (sut/get-balance b))))))

(deftest total-balance-test
  (testing "total balance is sum of all accounts"
    (let [accounts (mapv #(sut/make-account %) [100 200 300])]
      (is (= 600 (sut/total-balance accounts))))))

(deftest concurrent-transfer-test
  (testing "total balance is invariant under concurrent transfers"
    (let [a (sut/make-account 500)
          b (sut/make-account 500)
          accounts [a b]
          initial-total (sut/total-balance accounts)
          ;; Back and forth, so neither account runs dry and money keeps moving.
          swap-money #(dotimes [_ 10000]
                        (sut/transfer a b 1)
                        (sut/transfer b a 1))]
      ;; Checking only at the end would miss money that vanishes mid-transfer.
      (is (= #{initial-total}
             (totals-during accounts [swap-money swap-money]))))))

(deftest many-accounts-test
  (testing "round-robin transfers preserve total"
    (let [n 5
          accounts (mapv #(sut/make-account (* % 100)) (range 1 (inc n)))
          initial-total (sut/total-balance accounts)
          thunks (for [i (range n)]
                   (let [from (nth accounts i)
                         to   (nth accounts (mod (inc i) n))]
                     #(dotimes [_ 10000] (sut/transfer from to 10))))]
      (is (= #{initial-total} (totals-during accounts thunks))))))
