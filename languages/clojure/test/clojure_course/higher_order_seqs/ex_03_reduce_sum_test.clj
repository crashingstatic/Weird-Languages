(ns clojure-course.higher-order-seqs.ex-03-reduce-sum-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.higher-order-seqs.ex-03-reduce-sum :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest sum-all-test
  (testing "empty collection"
    (is (= 0 (sut/sum-all []))))
  (testing "single element"
    (is (= 5 (sut/sum-all [5]))))
  (testing "several elements"
    (is (= 15 (sut/sum-all [1 2 3 4 5]))))
  (testing "negatives"
    (is (= -6 (sut/sum-all [-1 -2 -3]))))
  (testing "mixed positive and negative"
    (is (= 0 (sut/sum-all [-3 -2 -1 0 1 2 3])))))

(deftest count-all-test
  (testing "empty collection"
    (is (= 0 (sut/count-all []))))
  (testing "one element"
    (is (= 1 (sut/count-all [7]))))
  (testing "several elements"
    (is (= 3 (sut/count-all [10 20 30]))))
  (testing "elements that aren't numbers"
    (is (= 4 (sut/count-all ["a" nil :b []])))))
