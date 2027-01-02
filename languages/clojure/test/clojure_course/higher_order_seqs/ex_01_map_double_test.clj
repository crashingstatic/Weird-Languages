(ns clojure-course.higher-order-seqs.ex-01-map-double-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.higher-order-seqs.ex-01-map-double :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest double-all-test
  (testing "empty collection"
    (is (= () (sut/double-all []))))
  (testing "single element"
    (is (= '(4) (sut/double-all [2]))))
  (testing "several elements"
    (is (= '(2 4 6 8 10) (sut/double-all [1 2 3 4 5]))))
  (testing "negative numbers"
    (is (= '(-2 -4 -6) (sut/double-all [-1 -2 -3]))))
  (testing "zeros"
    (is (= '(0 0 0) (sut/double-all [0 0 0])))))

(deftest deltas-test
  (testing "square numbers"
    (is (= '(3 5 7) (sut/deltas [1 4 9 16]))))
  (testing "down and up again"
    (is (= '(-4 1) (sut/deltas [5 1 2]))))
  (testing "one element has nothing before it"
    (is (= () (sut/deltas [5]))))
  (testing "empty collection"
    (is (= () (sut/deltas [])))))
