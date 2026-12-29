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

(deftest no-deadlock-test
  (testing "opposing transfers complete without deadlock"
    (let [a (sut/make-account 1000)
          b (sut/make-account 1000)
          initial-total (+ (sut/get-balance a) (sut/get-balance b))
          a->b #(dotimes [_ 20000] (sut/transfer a b 1))
          b->a #(dotimes [_ 20000] (sut/transfer b a 1))]
      (is (true? (finishes-within? 10000 [a->b b->a a->b b->a]))
          "transfers never finished: deadlock")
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
      (is (true? (finishes-within? 10000 thunks))
          "transfers never finished: deadlock")
      (is (= initial-total (reduce + (map sut/get-balance accounts)))))))
