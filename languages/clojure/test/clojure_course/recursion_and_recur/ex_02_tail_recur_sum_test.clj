(ns clojure-course.recursion-and-recur.ex-02-tail-recur-sum-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.recursion-and-recur.ex-02-tail-recur-sum :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest alternating-sum-test
  (testing "empty list"
    (is (= 0 (sut/alternating-sum []))))
  (testing "one element"
    (is (= 42 (sut/alternating-sum [42]))))
  (testing "two elements: 10 - 3"
    (is (= 7 (sut/alternating-sum [10 3]))))
  (testing "three elements: 9 - (4 - 1)"
    (is (= 6 (sut/alternating-sum [9 4 1]))))
  (testing "four elements: 9 - (4 - (1 - 7))"
    (is (= -1 (sut/alternating-sum [9 4 1 7]))))
  (testing "large input does not blow the stack"
    (is (= -500000 (sut/alternating-sum (range 1 1000001))))))
