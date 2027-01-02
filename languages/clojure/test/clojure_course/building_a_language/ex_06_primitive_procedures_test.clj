(ns clojure-course.building-a-language.ex-06-primitive-procedures-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.building-a-language.ex-06-primitive-procedures :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest arithmetic-test
  (testing "addition"
    (is (= 5 (sut/tiny-eval '(+ 2 3) (sut/make-global-env)))))
  (testing "subtraction"
    (is (= 7 (sut/tiny-eval '(- 10 3) (sut/make-global-env)))))
  (testing "multiplication"
    (is (= 12 (sut/tiny-eval '(* 3 4) (sut/make-global-env)))))
  (testing "division"
    (is (= 5 (sut/tiny-eval '(/ 10 2) (sut/make-global-env))))))

(deftest comparison-test
  (testing "equality"
    (is (true? (sut/tiny-eval '(= 1 1) (sut/make-global-env))))
    (is (false? (sut/tiny-eval '(= 1 2) (sut/make-global-env)))))
  (testing "less than"
    (is (true? (sut/tiny-eval '(< 1 2) (sut/make-global-env))))
    (is (false? (sut/tiny-eval '(< 2 1) (sut/make-global-env)))))
  (testing "greater than"
    (is (true? (sut/tiny-eval '(> 3 1) (sut/make-global-env)))))
  (testing "not"
    (is (true? (sut/tiny-eval '(not false) (sut/make-global-env))))
    (is (false? (sut/tiny-eval '(not true) (sut/make-global-env))))))

(deftest nested-expressions-test
  (testing "nested arithmetic"
    (is (= 10 (sut/tiny-eval '(+ (* 2 3) (- 7 3)) (sut/make-global-env))))))

(deftest define-and-use-test
  (testing "define a variable and use it in an expression"
    (let [env (sut/make-global-env)]
      (sut/tiny-eval '(define x 10) env)
      (is (= 15 (sut/tiny-eval '(+ x 5) env))))))

(deftest conditional-with-comparison-test
  (testing "if with comparison predicate"
    (is (= "yes" (sut/tiny-eval '(if (< 1 2) "yes" "no") (sut/make-global-env))))))

(deftest apply-primitive-test
  (testing "calls the Clojure function"
    (is (= 3 (sut/apply-primitive {:type :primitive :fn +} [1 2])))
    (is (= "ab" (sut/apply-primitive {:type :primitive :fn str} ["a" "b"])))))

(deftest and-test
  (testing "true if everything is, and it gives the last value"
    (is (true? (sut/tiny-eval '(and true (< 1 2)) (sut/make-global-env))))
    (is (= 2 (sut/tiny-eval '(and 1 2) (sut/make-global-env))))
    (is (= 6 (sut/tiny-eval '(and true 5 (+ 1 2 3)) (sut/make-global-env)))))
  (testing "gives the first value that's false or nil"
    (is (false? (sut/tiny-eval '(and 1 (> 1 2) 3) (sut/make-global-env))))
    (is (nil? (sut/tiny-eval '(and nil false) (sut/make-global-env)))))
  (testing "what comes after it isn't evaluated"
    (is (false? (sut/tiny-eval '(and false (undefined-thing)) (sut/make-global-env))))
    (is (false? (sut/tiny-eval '(and true (not 1) undefined-thing) (sut/make-global-env)))))
  (testing "without arguments, and with one"
    (is (true? (sut/tiny-eval '(and) (sut/make-global-env))))
    (is (= 7 (sut/tiny-eval '(and 7) (sut/make-global-env))))))
