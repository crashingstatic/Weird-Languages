(ns clojure-course.macros-and-code-as-data.ex-03-when-positive-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.macros-and-code-as-data.ex-03-when-positive :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest positive-test
  (testing "the body can use the value under the name that the caller chose"
    (is (= 50 (sut/when-positive [n (- 7 2)] (* n 10))))
    (is (= 7 (sut/when-positive [what-is-left (+ 3 4)] what-is-left))))
  (testing "all of the body runs, and the last value is the answer"
    (let [seen (atom [])]
      (is (= :done (sut/when-positive [n 1]
                     (swap! seen conj n)
                     (swap! seen conj (inc n))
                     :done)))
      (is (= [1 2] @seen)))))

(deftest not-positive-test
  (testing "zero and negative numbers give nil"
    (is (nil? (sut/when-positive [n 0] [:never n])))
    (is (nil? (sut/when-positive [n -3] [:never n]))))
  (testing "the body doesn't run"
    (let [runs (atom 0)]
      (sut/when-positive [n -1] (swap! runs + n 2))
      (is (= 0 @runs)))))

(deftest runs-once-test
  (testing "the expression runs once if it's positive"
    (let [runs (atom 0)]
      (is (= [1 1] (sut/when-positive [n (swap! runs inc)] [n n])))
      (is (= 1 @runs))))
  (testing "and once if it isn't"
    (let [runs (atom -5)]
      (sut/when-positive [n (swap! runs inc)] n)
      (is (= -4 @runs)))))
