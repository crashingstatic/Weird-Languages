(ns clojure-course.state-identity-concurrency.ex-04-thread-safe-counter-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.state-identity-concurrency.ex-04-thread-safe-counter :as sut]))

(use-fixtures :each (timeout-after 30000))

(deftest one-thread-test
  (testing "a new counter has given out nothing"
    (is (= 0 (sut/get-count (sut/make-counter)))))
  (testing "next-id! counts from 1"
    (let [c (sut/make-counter)]
      (is (= 1 (sut/next-id! c)))
      (is (= 2 (sut/next-id! c)))
      (is (= 2 (sut/get-count c)))))
  (testing "a block starts after the last number, and the next one starts after the block"
    (let [c (sut/make-counter)]
      (sut/next-id! c)
      (is (= [2 3 4] (sut/take-ids! c 3)))
      (is (= 5 (sut/next-id! c)))
      (is (= [6] (sut/take-ids! c 1)))
      (is (= 6 (sut/get-count c)))))
  (testing "counters are independent"
    (let [a (sut/make-counter)
          b (sut/make-counter)]
      (sut/take-ids! a 10)
      (is (= 1 (sut/next-id! b))))))

(defn- ids-from-many-threads
  "Runs `take!` on 50 threads at once, `n` times on each. Gives all the numbers that they got."
  [n take!]
  (let [start   (promise)
        threads (doall (for [_ (range 50)]
                         (future @start (doall (mapcat (fn [_] (take!)) (range n))))))]
    (deliver start true)
    (vec (mapcat deref threads))))

(deftest many-threads-test
  (testing "next-id! never gives a number twice"
    (let [c   (sut/make-counter)
          ids (ids-from-many-threads 1000 #(vector (sut/next-id! c)))]
      (is (= 50000 (count (distinct ids))))
      (is (= 50000 (sut/get-count c)))))
  (testing "nobody gets a number from somebody else's block"
    (let [c   (sut/make-counter)
          ids (ids-from-many-threads 500 #(cons (sut/next-id! c) (sut/take-ids! c 3)))]
      (is (= 100000 (count (distinct ids))))
      (is (= 100000 (sut/get-count c))))))
