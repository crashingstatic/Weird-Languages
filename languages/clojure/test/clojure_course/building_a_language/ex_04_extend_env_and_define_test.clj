(ns clojure-course.building-a-language.ex-04-extend-env-and-define-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.building-a-language.ex-04-extend-env-and-define :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest extend-env-test
  (testing "creates a new frame with bindings"
    (let [env (sut/extend-env () ["x" "y"] [1 2])]
      (is (= 1 (sut/lookup-var env "x")))
      (is (= 2 (sut/lookup-var env "y"))))))

(deftest extend-env-shadows-test
  (testing "new frame shadows outer bindings"
    (let [outer (sut/extend-env () ["x"] [10])
          inner (sut/extend-env outer ["x"] [99])]
      (is (= 99 (sut/lookup-var inner "x"))))))

(deftest extend-env-preserves-outer-test
  (testing "outer bindings remain accessible"
    (let [outer (sut/extend-env () ["x"] [10])
          inner (sut/extend-env outer ["y"] [20])]
      (is (= 10 (sut/lookup-var inner "x")))
      (is (= 20 (sut/lookup-var inner "y"))))))

(deftest define-var-test
  (testing "adds a new binding to the current frame"
    (let [env (sut/extend-env () [] [])]
      (sut/define-var! env "x" 42)
      (is (= 42 (sut/lookup-var env "x"))))))

(deftest define-var-overwrites-test
  (testing "overwrites an existing binding in the current frame"
    (let [env (sut/extend-env () ["x"] [1])]
      (sut/define-var! env "x" 99)
      (is (= 99 (sut/lookup-var env "x"))))))

(deftest define-var-returns-value-test
  (testing "returns the defined value"
    (let [env (sut/extend-env () [] [])]
      (is (= 42 (sut/define-var! env "x" 42))))))

(deftest old-environment-test
  (testing "extending an environment leaves the old one alone"
    (let [outer (sut/extend-env () ["x"] [10])]
      (sut/extend-env outer ["x" "y"] [99 20])
      (is (= 10 (sut/lookup-var outer "x")))
      (is (thrown-with-msg? Exception #"Unbound variable" (sut/lookup-var outer "y")))))
  (testing "defining a name inside hides the outer one, and doesn't change it"
    (let [outer (sut/extend-env () ["x"] [10])
          inner (sut/extend-env outer [] [])]
      (sut/define-var! inner "x" 99)
      (is (= 99 (sut/lookup-var inner "x")))
      (is (= 10 (sut/lookup-var outer "x"))))))

(deftest defined-later-test
  (testing "a name that's defined outside afterwards can be seen inside"
    (let [outer (sut/extend-env () [] [])
          inner (sut/extend-env outer ["n"] [5])]
      (sut/define-var! outer "factorial" :a-procedure)
      (is (= :a-procedure (sut/lookup-var inner "factorial")))))
  (testing "a name that's changed outside is changed inside as well"
    (let [outer (sut/extend-env () ["x"] [1])
          inner (sut/extend-env outer [] [])]
      (sut/define-var! outer "x" 2)
      (is (= 2 (sut/lookup-var inner "x"))))))
