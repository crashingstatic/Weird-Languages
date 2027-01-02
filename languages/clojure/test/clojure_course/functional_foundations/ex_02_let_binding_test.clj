(ns clojure-course.functional-foundations.ex-02-let-binding-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.functional-foundations.ex-02-let-binding :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest hms-test
  (testing "less than a minute"
    (is (= [0 0 59] (sut/hms 59))))
  (testing "a whole minute"
    (is (= [0 1 0] (sut/hms 60))))
  (testing "one of each"
    (is (= [1 1 1] (sut/hms 3661))))
  (testing "minutes stay below 60"
    (is (= [2 0 0] (sut/hms 7200)))
    (is (= [1 59 59] (sut/hms 7199))))
  (testing "nothing"
    (is (= [0 0 0] (sut/hms 0)))))

(deftest what-f-returns-test
  (testing "the value of the expression"
    (is (= (let [x 1
                 f (fn [] x)
                 x 2]
             (f))
           sut/what-f-returns))))
