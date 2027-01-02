(ns clojure-course.building-a-language.ex-03-env-lookup-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.building-a-language.ex-03-env-lookup :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest lookup-single-frame-test
  (testing "finds variable in a single frame"
    (let [env (list (atom {"x" 42}))]
      (is (= 42 (sut/lookup-var env "x"))))))

(deftest lookup-inner-frame-test
  (testing "finds variable in the innermost frame first"
    (let [env (list (atom {"x" 10})
                    (atom {"x" 99}))]
      (is (= 10 (sut/lookup-var env "x"))))))

(deftest lookup-outer-frame-test
  (testing "walks to outer frame when not in inner"
    (let [env (list (atom {"x" 1})
                    (atom {"y" 2}))]
      (is (= 2 (sut/lookup-var env "y"))))))

(deftest lookup-multiple-frames-test
  (testing "walks through multiple frames"
    (let [env (list (atom {"a" 1})
                    (atom {"b" 2})
                    (atom {"c" 3}))]
      (is (= 3 (sut/lookup-var env "c"))))))

(deftest lookup-false-and-nil-test
  (testing "a variable can be false or nil"
    (let [env (list (atom {"off" false, "nothing" nil})
                    (atom {"off" true, "nothing" 7}))]
      (is (false? (sut/lookup-var env "off")))
      (is (nil? (sut/lookup-var env "nothing"))))))

(deftest lookup-unbound-throws-test
  (testing "throws for unbound variable"
    (let [env (list (atom {"x" 1}))]
      (is (thrown-with-msg? clojure.lang.ExceptionInfo
                            #"Unbound variable"
                            (sut/lookup-var env "z"))))))

(deftest lookup-empty-env-throws-test
  (testing "throws for empty environment"
    (is (thrown-with-msg? clojure.lang.ExceptionInfo
                          #"Unbound variable"
                          (sut/lookup-var () "x")))))
