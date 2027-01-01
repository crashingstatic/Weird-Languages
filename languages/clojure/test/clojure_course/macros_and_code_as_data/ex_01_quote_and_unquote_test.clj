(ns clojure-course.macros-and-code-as-data.ex-01-quote-and-unquote-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.macros-and-code-as-data.ex-01-quote-and-unquote :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest quoted-symbol-test
  (testing "returns the symbol hello"
    (is (symbol? (sut/quoted-symbol)))
    (is (= 'hello (sut/quoted-symbol)))))

(deftest make-inc-form-test
  (testing "returns a list starting with inc"
    (let [form (sut/make-inc-form 5)]
      (is (seq? form))
      (is (= 'clojure.core/inc (first form)))
      (is (= 5 (second form)))))
  (testing "works with a symbol"
    (let [form (sut/make-inc-form 'x)]
      (is (= 'x (second form))))))

(deftest make-sum-form-test
  (testing "splices args into a + form"
    (let [form (sut/make-sum-form [1 2 3])]
      (is (seq? form))
      (is (= 'clojure.core/+ (first form)))
      (is (= [1 2 3] (rest form)))))
  (testing "empty args"
    (let [form (sut/make-sum-form [])]
      (is (= '(clojure.core/+) form)))))

(deftest make-let-form-test
  (testing "the symbol, the value and the body are in their places"
    (is (= '(clojure.core/let [x 5] (inc x))
           (sut/make-let-form 'x 5 '(inc x))))
    (is (= '(clojure.core/let [total (+ 1 2)] total)
           (sut/make-let-form 'total '(+ 1 2) 'total))))
  (testing "what comes out is code that runs"
    (is (= 6 (eval (sut/make-let-form 'x 5 '(inc x)))))))
