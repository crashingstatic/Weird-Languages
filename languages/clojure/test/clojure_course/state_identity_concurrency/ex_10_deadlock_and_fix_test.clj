(ns clojure-course.state-identity-concurrency.ex-10-deadlock-and-fix-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.state-identity-concurrency.ex-10-deadlock-and-fix :as sut]))

(use-fixtures :each (timeout-after 30000))

(defn- finishes-within?
  "Run each thunk on its own thread, all released together. True if they all
   finish within `ms`, false if any is still stuck (e.g. deadlocked)."
  [ms thunks]
  (let [start    (promise)
        futures  (mapv (fn [thunk] (future @start (thunk))) thunks)
        deadline (+ (System/currentTimeMillis) ms)]
    (deliver start true)
    (every? (fn [f]
              (let [left (max 0 (- deadline (System/currentTimeMillis)))]
                (not= ::timeout (deref f left ::timeout))))
            futures)))

(deftest basic-transfer-test
  (testing "successful transfer"
    (let [a (sut/make-account 100)
          b (sut/make-account 50)]
      (is (true? (sut/transfer a b 30)))
      (is (= 70 (sut/get-balance a)))
      (is (= 80 (sut/get-balance b)))))
  (testing "rejected transfer"
    (let [a (sut/make-account 10)
          b (sut/make-account 50)]
      (is (nil? (sut/transfer a b 20)))
      (is (= 10 (sut/get-balance a)))
      (is (= 50 (sut/get-balance b))))))

(deftest locks-test
  (testing "a transfer waits while somebody else holds the lock of one of its accounts"
    (let [a (sut/make-account 100)
          b (sut/make-account 50)]
      (doseq [[account balances] [[a [100 50]] [b [90 60]]]]
        (let [waiting (locking account
                        (let [waiting (future (sut/transfer a b 10))]
                          (Thread/sleep 200)
                          (is (not (realized? waiting)))
                          (is (= balances [(sut/get-balance a) (sut/get-balance b)])
                              "it hasn't moved anything yet")
                          waiting))]
          (is (true? (deref waiting 5000 :still-waiting))))))))

(defn- both-finish?
  "Starts a transfer from a to b and one from b to a while this thread holds the lock of one account,
   so they stand in line for it. Then lets go. True if both finish."
  [which-held b-first?]
  (let [a    (sut/make-account 100)
        b    (sut/make-account 100)
        ways (if b-first? [[b a] [a b]] [[a b] [b a]])
        transfers (locking (which-held [a b])
                    (mapv (fn [[from to]]
                            (let [transfer (future (sut/transfer from to 1))]
                              (Thread/sleep 100)
                              transfer))
                          ways))]
    (every? #(not= ::stuck (deref % 2000 ::stuck)) transfers)))

(deftest opposite-directions-test
  (testing "two transfers in opposite directions don't wait for each other forever"
    ;; Who's next in line for a lock is up to Java. So try every order.
    (doseq [which-held [first second]
            b-first?   [false true]]
      (is (true? (both-finish? which-held b-first?)) "deadlock"))))

(deftest no-deadlock-test
  (testing "opposing transfers complete without deadlock"
    (let [a (sut/make-account 1000)
          b (sut/make-account 1000)
          initial-total (+ (sut/get-balance a) (sut/get-balance b))
          a->b #(dotimes [_ 20000] (sut/transfer a b 1))
          b->a #(dotimes [_ 20000] (sut/transfer b a 1))]
      (is (true? (finishes-within? 5000 [a->b b->a a->b b->a]))
          "deadlock: the transfers never finished")
      (is (= initial-total
             (+ (sut/get-balance a) (sut/get-balance b)))))))

(deftest stress-test
  (testing "many concurrent opposing transfers preserve total"
    (let [accounts (mapv sut/make-account [500 500 500])
          initial-total (reduce + (map sut/get-balance accounts))
          thunks (for [i (range 6)]
                   (let [from (nth accounts (mod i 3))
                         to   (nth accounts (mod (inc i) 3))]
                     #(dotimes [_ 10000] (sut/transfer from to 1))))]
      (is (true? (finishes-within? 5000 thunks))
          "deadlock: the transfers never finished")
      (is (= initial-total (reduce + (map sut/get-balance accounts)))))))
