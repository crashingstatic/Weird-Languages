(ns clojure-course.recursion-and-recur.ex-03-accumulator-pattern-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.recursion-and-recur.ex-03-accumulator-pattern :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest digits->number-test
  (testing "no digits"
    (is (= 0 (sut/digits->number []))))
  (testing "one digit"
    (is (= 7 (sut/digits->number [7]))))
  (testing "a zero in the middle"
    (is (= 402 (sut/digits->number [4 0 2]))))
  (testing "a zero at the end"
    (is (= 20 (sut/digits->number [2 0]))))
  (testing "a zero at the start"
    (is (= 7 (sut/digits->number [0 0 7]))))
  (testing "a longer number"
    (is (= 9876543210 (sut/digits->number [9 8 7 6 5 4 3 2 1 0]))))
  (testing "large input does not blow the stack"
    (is (= 1 (sut/digits->number (concat (repeat 1000000 0) [1]))))))
