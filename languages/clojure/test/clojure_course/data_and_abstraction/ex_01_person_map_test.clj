(ns clojure-course.data-and-abstraction.ex-01-person-map-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.data-and-abstraction.ex-01-person-map :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest person-test
  (testing "person is a map"
    (is (map? sut/person)))
  (testing "has :name"
    (is (string? (:name sut/person))))
  (testing "has :age"
    (is (integer? (:age sut/person))))
  (testing "has :email"
    (is (string? (:email sut/person)))))

(deftest greet-test
  (testing "greets by name"
    (is (= "Hello, Alice!" (sut/greet {:name "Alice"}))))
  (testing "greets different name"
    (is (= "Hello, Bob!" (sut/greet {:name "Bob"}))))
  (testing "uses the person var"
    (is (= (str "Hello, " (:name sut/person) "!")
           (sut/greet sut/person))))
  (testing "someone without a name"
    (is (= "Hello, stranger!" (sut/greet {})))
    (is (= "Hello, stranger!" (sut/greet {:age 30})))))
