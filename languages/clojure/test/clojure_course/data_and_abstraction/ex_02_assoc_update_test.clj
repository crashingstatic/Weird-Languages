(ns clojure-course.data-and-abstraction.ex-02-assoc-update-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.data-and-abstraction.ex-02-assoc-update :as sut]))

(use-fixtures :each (timeout-after 10000))

(def ^:private alice {:name "Alice" :age 30 :email "alice@example.com"})

(deftest set-name-test
  (testing "replaces name"
    (is (= "Bob" (:name (sut/set-name alice "Bob")))))
  (testing "preserves other fields"
    (let [result (sut/set-name alice "Bob")]
      (is (= 30 (:age result)))
      (is (= "alice@example.com" (:email result)))))
  (testing "original unchanged"
    (sut/set-name alice "Bob")
    (is (= "Alice" (:name alice)))))

(deftest birthday-test
  (testing "increments age"
    (is (= 31 (:age (sut/birthday alice)))))
  (testing "preserves other fields"
    (is (= "Alice" (:name (sut/birthday alice)))))
  (testing "stacks"
    (is (= 32 (:age (sut/birthday (sut/birthday alice)))))))

(deftest move-key-test
  (testing "the value moves, and the old key is gone"
    (is (= {:name "Alice" :age 30 :mail "alice@example.com"}
           (sut/move-key alice :email :mail))))
  (testing "a key that isn't there"
    (is (= alice (sut/move-key alice :phone :mobile))))
  (testing "a value of nil moves too"
    (is (= {:b nil} (sut/move-key {:a nil} :a :b))))
  (testing "to the same key"
    (is (= alice (sut/move-key alice :name :name))))
  (testing "original unchanged"
    (is (= "alice@example.com" (:email alice)))))
