(ns clojure-course.macros-and-code-as-data.ex-04-when-not-from-scratch-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.macros-and-code-as-data.ex-04-when-not-from-scratch :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest when-not-fn-test
  (testing "calls the function if the condition is false or nil"
    (is (= :yes (sut/when-not-fn false (fn [] :yes))))
    (is (= :yes (sut/when-not-fn nil (fn [] :yes)))))
  (testing "leaves it alone otherwise"
    (let [calls (atom 0)]
      (is (nil? (sut/when-not-fn 42 #(swap! calls inc))))
      (is (= 0 @calls)))))

(deftest returns-body-when-falsy-test
  (testing "returns body value when condition is false"
    (is (= :yes (sut/my-when-not false :yes))))
  (testing "returns body value when condition is nil"
    (is (= :yes (sut/my-when-not nil :yes)))))

(deftest returns-nil-when-truthy-test
  (testing "returns nil when condition is true"
    (is (nil? (sut/my-when-not true :nope))))
  (testing "returns nil when condition is truthy"
    (is (nil? (sut/my-when-not 42 :nope)))))

(deftest does-not-evaluate-body-when-truthy-test
  (testing "body is NOT evaluated when condition is truthy"
    (let [counter (atom 0)]
      (sut/my-when-not true (swap! counter inc))
      (is (= 0 @counter) "body was evaluated when it shouldn't have been"))))

(deftest evaluates-multiple-body-forms-test
  (testing "evaluates all body forms and returns last"
    (let [a (atom 0)]
      (is (= :done (sut/my-when-not false
                      (swap! a inc)
                      (swap! a inc)
                      :done)))
      (is (= 2 @a)))))

(deftest macro-leaves-the-decision-to-the-function-test
  (testing "with another when-not-fn, the macro does something else"
    (with-redefs [sut/when-not-fn (fn [condition f] [condition (f)])]
      (is (= [true :ran] (sut/my-when-not true :ran)))))
  (testing "the function can decide not to run the body"
    (let [runs (atom 0)]
      (with-redefs [sut/when-not-fn (fn [_ _] :refused)]
        (is (= :refused (sut/my-when-not false (swap! runs inc))))
        (is (= 0 @runs))))))
