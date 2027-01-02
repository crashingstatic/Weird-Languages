(ns clojure-course.data-and-abstraction.ex-03-destructure-args-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.data-and-abstraction.ex-03-destructure-args :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest full-name-test
  (testing "basic name"
    (is (= "Alice Smith" (sut/full-name {:first "Alice" :last "Smith"}))))
  (testing "different name"
    (is (= "Bob Jones" (sut/full-name {:first "Bob" :last "Jones"}))))
  (testing "extra keys ignored"
    (is (= "Eve Lee" (sut/full-name {:first "Eve" :last "Lee" :age 25})))))

(deftest midpoint-test
  (testing "starting at the origin"
    (is (= [1.0 2.0] (sut/midpoint {:from [0 0] :to [2 4]}))))
  (testing "same point"
    (is (= [3.0 4.0] (sut/midpoint {:from [3 4] :to [3 4]}))))
  (testing "negative coordinates"
    (is (= [0.0 0.0] (sut/midpoint {:from [-5 -5] :to [5 5]}))))
  (testing "fractional result"
    (is (= [1.5 2.5] (sut/midpoint {:from [1 2] :to [2 3]})))))
