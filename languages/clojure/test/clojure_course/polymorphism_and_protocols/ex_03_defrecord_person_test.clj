(ns clojure-course.polymorphism-and-protocols.ex-03-defrecord-person-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.polymorphism-and-protocols.ex-03-defrecord-person :as sut]))

(use-fixtures :each (timeout-after 10000))

(def ^:private ann (sut/->Employee "Ann" "nurse" 52000))

(deftest describe-test
  (testing "an employee with a name"
    (is (= "Ann (nurse) earns $52000" (sut/describe ann)))
    (is (= "Bob (cook) earns $41000" (sut/describe (sut/->Employee "Bob" "cook" 41000))))))

(deftest anonymize-test
  (testing "the name is gone, and the rest is still there"
    (let [someone (sut/anonymize ann)]
      (is (nil? (:name someone)))
      (is (= "nurse" (:role someone)))
      (is (= 52000 (:salary someone)))))
  (testing "describe still works"
    (is (= "Someone (nurse) earns $52000" (sut/describe (sut/anonymize ann)))))
  (testing "the original hasn't changed"
    (sut/anonymize ann)
    (is (= "Ann" (:name ann)))))
