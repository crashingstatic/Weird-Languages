(ns clojure-course.polymorphism-and-protocols.ex-02-defprotocol-greet-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.polymorphism-and-protocols.ex-02-defprotocol-greet :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest person-greet-test
  (testing "a person is greeted by name"
    (is (= "Hello, Alice!" (sut/greet (sut/->Person "Alice"))))
    (is (= "Hello, Bob!" (sut/greet (sut/->Person "Bob"))))))

(deftest string-greet-test
  (testing "a plain string is a name"
    (is (= "Hello, Bob!" (sut/greet "Bob")))
    (is (= "Hello, Alice!" (sut/greet "Alice")))))

(deftest nil-greet-test
  (testing "nil is somebody that we don't know"
    (is (= "Hello, whoever you are!" (sut/greet nil)))))

(deftest anything-else-test
  (testing "anything else is an error"
    (is (thrown? IllegalArgumentException (sut/greet 42)))
    (is (thrown? IllegalArgumentException (sut/greet [1 2])))))
