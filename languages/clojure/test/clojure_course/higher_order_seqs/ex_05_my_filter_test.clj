(ns clojure-course.higher-order-seqs.ex-05-my-filter-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.higher-order-seqs.ex-05-my-filter :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest my-filter-test
  (testing "empty collection"
    (is (= () (sut/my-filter even? []))))
  (testing "all match"
    (is (= '(2 4 6) (sut/my-filter even? [2 4 6]))))
  (testing "none match"
    (is (= () (sut/my-filter even? [1 3 5]))))
  (testing "mixed"
    (is (= '(2 4 6) (sut/my-filter even? [1 2 3 4 5 6]))))
  (testing "with pos?"
    (is (= '(1 2 3) (sut/my-filter pos? [-2 -1 0 1 2 3]))))
  (testing "with string predicate"
    (is (= '("ab" "abc") (sut/my-filter #(> (count %) 1) ["a" "ab" "abc"]))))
  (testing "preserves order"
    (is (= '(1 3 5 7 9) (sut/my-filter odd? (range 10)))))
  (testing "nil can be kept too"
    (is (= '(nil nil) (sut/my-filter nil? [1 nil 2 nil]))))
  (testing "the predicate may return something other than true"
    (is (= '(1 2) (sut/my-filter identity [1 nil 2])))))
