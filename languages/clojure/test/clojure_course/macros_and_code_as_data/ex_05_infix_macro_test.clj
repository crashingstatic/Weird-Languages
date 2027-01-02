(ns clojure-course.macros-and-code-as-data.ex-05-infix-macro-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.macros-and-code-as-data.ex-05-infix-macro :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest addition-test
  (testing "infix addition"
    (is (= 3 (sut/infix 1 + 2)))
    (is (= 0 (sut/infix -1 + 1)))))

(deftest subtraction-test
  (testing "infix subtraction"
    (is (= 7 (sut/infix 10 - 3)))))

(deftest multiplication-test
  (testing "infix multiplication"
    (is (= 12 (sut/infix 3 * 4)))))

(deftest division-test
  (testing "infix division"
    (is (= 5 (sut/infix 10 / 2)))))

(deftest comparison-test
  (testing "infix comparison"
    (is (true? (sut/infix 1 < 2)))
    (is (false? (sut/infix 2 < 1)))
    (is (true? (sut/infix 5 = 5)))))

(deftest nested-test
  (testing "nested infix via expressions"
    (is (= 7 (sut/infix (sut/infix 1 + 2) + (sut/infix 2 * 2))))))

(deftest precedence-test
  (testing "* and / come before + and -"
    (is (= 7 (sut/infix 1 + 2 * 3)))
    (is (= 7 (sut/infix 2 * 3 + 1)))
    (is (= 26 (sut/infix 2 * 3 + 4 * 5)))
    (is (= 8 (sut/infix 10 - 8 / 4))))
  (testing "comparisons come last"
    (is (true? (sut/infix 2 * 3 + 4 * 5 = 26)))
    (is (true? (sut/infix 1 + 2 < 2 * 2)))
    (is (false? (sut/infix 9 >= 5 + 5)))))

(deftest left-to-right-test
  (testing "operators on the same level go from left to right"
    (is (= 5 (sut/infix 10 - 3 - 2)))
    (is (= 2 (sut/infix 100 / 10 / 5)))
    (is (= 11 (sut/infix 10 - 2 + 3)))
    (is (= 20 (sut/infix 8 / 2 * 5)))))

(deftest any-expression-test
  (testing "variables and calls can stand between the operators"
    (let [x  4
          xs [1 2 3]]
      (is (= 11 (sut/infix x * 2 + (count xs))))
      (is (= 10 (sut/infix x + (reduce + xs))))
      (is (true? (sut/infix (first xs) + (second xs) = (last xs)))))))
