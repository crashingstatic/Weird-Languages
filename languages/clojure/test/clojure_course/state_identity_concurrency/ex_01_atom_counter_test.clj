(ns clojure-course.state-identity-concurrency.ex-01-atom-counter-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.state-identity-concurrency.ex-01-atom-counter :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest make-counter-test
  (testing "new counter starts at 0"
    (is (= 0 (sut/get-count (sut/make-counter))))))

(deftest increment-test
  (testing "increment adds 1"
    (let [c (sut/make-counter)]
      (sut/increment c)
      (is (= 1 (sut/get-count c)))))
  (testing "multiple increments"
    (let [c (sut/make-counter)]
      (dotimes [_ 5] (sut/increment c))
      (is (= 5 (sut/get-count c))))))

(deftest independent-counters-test
  (testing "counters are independent"
    (let [c1 (sut/make-counter)
          c2 (sut/make-counter)]
      (sut/increment c1)
      (sut/increment c1)
      (sut/increment c2)
      (is (= 2 (sut/get-count c1)))
      (is (= 1 (sut/get-count c2))))))

(deftest record-high-test
  (testing "a better score replaces the old one"
    (let [best (atom 10)]
      (sut/record-high! best 25)
      (is (= 25 @best))))
  (testing "a worse score changes nothing"
    (let [best (atom 10)]
      (sut/record-high! best 3)
      (is (= 10 @best))))
  (testing "one score after the other"
    (let [best (atom 0)]
      (doseq [score [5 12 7 12 -3]]
        (sut/record-high! best score))
      (is (= 12 @best)))))
