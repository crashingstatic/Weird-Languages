(ns clojure-course.recursion-and-recur.ex-06-my-nth-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.recursion-and-recur.ex-06-my-nth :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest my-nth-test
  (testing "first element"
    (is (= :a (sut/my-nth [:a :b :c] 0))))
  (testing "middle element"
    (is (= :b (sut/my-nth [:a :b :c] 1))))
  (testing "last element"
    (is (= :c (sut/my-nth [:a :b :c] 2))))
  (testing "single-element sequence"
    (is (= 42 (sut/my-nth [42] 0))))
  (testing "negative index throws"
    (is (thrown? IndexOutOfBoundsException (sut/my-nth [:a :b] -1))))
  (testing "index beyond end throws"
    (is (thrown? IndexOutOfBoundsException (sut/my-nth [:a :b] 2))))
  (testing "index way beyond end throws"
    (is (thrown? IndexOutOfBoundsException (sut/my-nth [:a :b] 100))))
  (testing "empty sequence throws"
    (is (thrown? IndexOutOfBoundsException (sut/my-nth [] 0))))
  (testing "nil is an element like any other"
    (is (nil? (sut/my-nth [:a nil] 1))))
  (testing "a sequence that never ends"
    (is (= 1000 (sut/my-nth (range) 1000)))))
