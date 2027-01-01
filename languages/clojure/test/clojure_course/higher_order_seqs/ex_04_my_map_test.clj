(ns clojure-course.higher-order-seqs.ex-04-my-map-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.higher-order-seqs.ex-04-my-map :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest my-map-test
  (testing "empty collection"
    (is (= () (sut/my-map inc []))))
  (testing "single element"
    (is (= '(2) (sut/my-map inc [1]))))
  (testing "several elements with inc"
    (is (= '(2 3 4 5) (sut/my-map inc [1 2 3 4]))))
  (testing "with str"
    (is (= '("1" "2" "3") (sut/my-map str [1 2 3]))))
  (testing "with anonymous function"
    (is (= '(1 4 9 16) (sut/my-map #(* % %) [1 2 3 4]))))
  (testing "preserves order"
    (is (= '(10 20 30) (sut/my-map #(* % 10) [1 2 3]))))
  (testing "works on lists"
    (is (= '(2 4 6) (sut/my-map #(* % 2) '(1 2 3)))))
  (testing "nil is an element like any other"
    (is (= '(true false) (sut/my-map nil? [nil 1])))))
