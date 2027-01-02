(ns clojure-course.functional-foundations.ex-01-hello-values-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.functional-foundations.ex-01-hello-values :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest pi-test
  (testing "pi is bound to 3.14159"
    (is (= 3.14159 sut/pi))))

(deftest greeting-test
  (testing "greeting is the expected string"
    (is (= "Hello, Clojure!" sut/greeting))))

(deftest circle-area-test
  (testing "the area of a circle"
    (is (< (Math/abs (- (sut/circle-area 1) 3.14159)) 1e-6))
    (is (< (Math/abs (- (sut/circle-area 0) 0.0)) 1e-6))
    (is (< (Math/abs (- (sut/circle-area 5) 78.53975)) 1e-4))
    (is (< (Math/abs (- (sut/circle-area 10) 314.159)) 1e-3))))

(deftest values-test
  (testing "the value of (/ 7 2)"
    (is (= (/ 7 2) sut/value-1)))
  (testing "the value of (< 1 5 3)"
    (is (= (< 1 5 3) sut/value-2)))
  (testing "the value of (* 2 (- 10 3 2))"
    (is (= (* 2 (- 10 3 2)) sut/value-3))))
