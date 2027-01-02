(ns clojure-course.state-identity-concurrency.ex-05-bank-account-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.state-identity-concurrency.ex-05-bank-account :as sut]))

(use-fixtures :each (timeout-after 30000))

(deftest basic-operations-test
  (testing "initial balance"
    (is (= 100 (sut/get-balance (sut/make-account 100)))))
  (testing "deposit"
    (let [acct (sut/make-account 100)]
      (sut/deposit acct 50)
      (is (= 150 (sut/get-balance acct)))))
  (testing "successful withdraw"
    (let [acct (sut/make-account 100)]
      (is (true? (sut/withdraw acct 30)))
      (is (= 70 (sut/get-balance acct)))))
  (testing "withdraw exact balance"
    (let [acct (sut/make-account 50)]
      (is (true? (sut/withdraw acct 50)))
      (is (= 0 (sut/get-balance acct)))))
  (testing "reject overdraft"
    (let [acct (sut/make-account 50)]
      (is (false? (sut/withdraw acct 100)))
      (is (= 50 (sut/get-balance acct))))))

(defn- withdraw-with-a-rival
  "Withdraws everything, while a rival on another thread does the same at the worst possible moment:
   after this withdrawal has read the balance, and before it changes it. Gives both answers.

   An atom runs its validator inside every update, just before the new value goes in. This one lets
   the rival go first."
  [acct amount]
  (let [armed? (atom false)
        rival  (promise)]
    (set-validator! acct (fn [_]
                           (when (compare-and-set! armed? true false)
                             (let [answer (future (sut/withdraw acct amount))]
                               (deliver rival answer)
                               (deref answer 500 nil)))
                           true))
    (reset! armed? true)
    (let [mine (sut/withdraw acct amount)]
      [mine (deref (deref rival 1000 (future nil)) 1000 nil)])))

(deftest rival-test
  (testing "two people withdraw the last 30 at the same moment"
    (let [acct (sut/make-account 30)]
      (is (= #{true false} (set (withdraw-with-a-rival acct 30)))
          "one is told that it paid, the other isn't")
      (is (= 0 (sut/get-balance acct))))))

(deftest concurrent-test
  (testing "balance never goes negative under contention"
    (let [acct (sut/make-account 1000)
          futures (doall (for [_ (range 200)]
                           (future (sut/withdraw acct 10))))]
      (doseq [f futures] @f)
      (let [balance (sut/get-balance acct)
            successes (count (filter true? (map deref futures)))]
        ;; exactly 100 withdrawals should succeed (1000 / 10)
        (is (= 100 successes))
        (is (= 0 balance)))))
  (testing "two withdrawals never spend the same money"
    ;; The account holds enough for one withdrawal at a time, and four threads
    ;; fight over it. Whoever withdraws the 1 must see a balance of 0 until
    ;; they put it back. If the balance check and the update are separate
    ;; steps, two threads get through together.
    (let [acct    (sut/make-account 1)
          start   (promise)
          lowest  (atom 0)
          futures (doall
                    (for [_ (range 4)]
                      (future
                        @start
                        (dotimes [_ 100000]
                          (when (sut/withdraw acct 1)
                            (swap! lowest min (sut/get-balance acct))
                            (sut/deposit acct 1))))))]
      (deliver start true)
      (is (true? (every? #(not= ::timeout (deref % 10000 ::timeout)) futures))
          "withdrawals never finished")
      (is (= 0 @lowest) "balance went negative")
      (is (= 1 (sut/get-balance acct)) "money was created or lost"))))
