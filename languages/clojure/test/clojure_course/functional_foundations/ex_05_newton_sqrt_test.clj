(ns clojure-course.functional-foundations.ex-05-newton-sqrt-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.functional-foundations.ex-05-newton-sqrt :as sut]))

(use-fixtures :each (timeout-after 10000))

(defn- close?
  "Is actual within 0.01% of expected?"
  [expected actual]
  (< (Math/abs (- (double actual) expected)) (* 1e-4 expected)))

(deftest improve-test
  (testing "a bad guess gets better"
    (is (close? 2.5 (sut/improve 1.0 4.0))))
  (testing "the right answer stays"
    (is (close? 2.0 (sut/improve 2.0 4.0)))))

(deftest good-enough?-test
  (testing "the right answer"
    (is (true? (sut/good-enough? 3.0 9.0))))
  (testing "far off"
    (is (false? (sut/good-enough? 2.0 9.0)))))

(deftest sqrt-test
  (testing "exact squares"
    (is (close? 2.0 (sut/sqrt 4)))
    (is (close? 3.0 (sut/sqrt 9)))
    (is (close? 100.0 (sut/sqrt 10000))))
  (testing "others"
    (is (close? 1.41421356 (sut/sqrt 2)))
    (is (close? 1.73205080 (sut/sqrt 3)))))

(deftest small-numbers-test
  (testing "the square root of 0.000001"
    (is (close? 0.001 (sut/sqrt 0.000001)))))

(deftest large-numbers-test
  (testing "the square root of 10000000000000"
    (is (close? 3162277.66 (sut/sqrt 10000000000000)))))
