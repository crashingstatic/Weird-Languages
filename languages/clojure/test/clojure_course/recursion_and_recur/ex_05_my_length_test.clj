(ns clojure-course.recursion-and-recur.ex-05-my-length-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.recursion-and-recur.ex-05-my-length :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest my-length-test
  (testing "empty"
    (is (= 0 (sut/my-length []))))
  (testing "one element"
    (is (= 1 (sut/my-length [:a]))))
  (testing "several elements"
    (is (= 5 (sut/my-length [10 20 30 40 50]))))
  (testing "strings"
    (is (= 3 (sut/my-length ["x" "y" "z"]))))
  (testing "1M elements — must not blow the stack"
    (is (= 1000000 (sut/my-length (range 1000000))))))

(deftest longest-run-test
  (testing "empty"
    (is (= 0 (sut/longest-run []))))
  (testing "no two neighbors are equal"
    (is (= 1 (sut/longest-run [1 2 1 2]))))
  (testing "a run in the middle"
    (is (= 3 (sut/longest-run [1 1 2 2 2 3]))))
  (testing "a run at the start"
    (is (= 3 (sut/longest-run [5 5 5 1 1]))))
  (testing "a run at the end"
    (is (= 2 (sut/longest-run [1 2 2]))))
  (testing "two runs of the same element don't add up"
    (is (= 2 (sut/longest-run [:a :a :b :a :a]))))
  (testing "nil is an element like any other"
    (is (= 1 (sut/longest-run [nil])))
    (is (= 2 (sut/longest-run [1 nil nil]))))
  (testing "1M elements — must not blow the stack"
    (is (= 1000000 (sut/longest-run (repeat 1000000 :x))))))
