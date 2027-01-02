(ns clojure-course.data-and-abstraction.ex-09-interval-arithmetic-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.data-and-abstraction.ex-09-interval-arithmetic :as sut]))

(use-fixtures :each (timeout-after 10000))

(defn- close? [a b]
  (< (Math/abs (- (double a) (double b))) 1e-6))

(deftest constructor-selector-test
  (testing "round-trip"
    (let [i (sut/make-interval 2 5)]
      (is (= 2 (sut/lower-bound i)))
      (is (= 5 (sut/upper-bound i)))))
  (testing "negative bounds"
    (let [i (sut/make-interval -3 -1)]
      (is (= -3 (sut/lower-bound i)))
      (is (= -1 (sut/upper-bound i))))))

(deftest add-interval-test
  (testing "[2,5] + [1,3] = [3,8]"
    (let [r (sut/add-interval (sut/make-interval 2 5)
                              (sut/make-interval 1 3))]
      (is (= 3 (sut/lower-bound r)))
      (is (= 8 (sut/upper-bound r)))))
  (testing "adding negative intervals"
    (let [r (sut/add-interval (sut/make-interval -5 -2)
                              (sut/make-interval -3 -1))]
      (is (= -8 (sut/lower-bound r)))
      (is (= -3 (sut/upper-bound r))))))

(deftest mul-interval-test
  (testing "positive * positive"
    (let [r (sut/mul-interval (sut/make-interval 2 3)
                              (sut/make-interval 4 5))]
      (is (= 8 (sut/lower-bound r)))
      (is (= 15 (sut/upper-bound r)))))
  (testing "positive * negative"
    (let [r (sut/mul-interval (sut/make-interval 2 3)
                              (sut/make-interval -5 -4))]
      (is (= -15 (sut/lower-bound r)))
      (is (= -8 (sut/upper-bound r)))))
  (testing "spanning zero * positive"
    (let [r (sut/mul-interval (sut/make-interval -2 3)
                              (sut/make-interval 4 5))]
      (is (= -10 (sut/lower-bound r)))
      (is (= 15 (sut/upper-bound r)))))
  (testing "both spanning zero"
    (let [r (sut/mul-interval (sut/make-interval -2 3)
                              (sut/make-interval -4 5))]
      (is (= -12 (sut/lower-bound r)))
      (is (= 15 (sut/upper-bound r))))))

(defn- interval? [lo hi i]
  (and (close? lo (sut/lower-bound i))
       (close? hi (sut/upper-bound i))))

(deftest div-interval-test
  (testing "[6,8] / [1,2] = [3,8]"
    (is (interval? 3 8 (sut/div-interval (sut/make-interval 6 8)
                                         (sut/make-interval 1 2)))))
  (testing "[1,1] / [2,4] = [1/4,1/2]"
    (is (interval? 0.25 0.5 (sut/div-interval (sut/make-interval 1 1)
                                              (sut/make-interval 2 4)))))
  (testing "a negative divisor"
    (is (interval? -2 1.5 (sut/div-interval (sut/make-interval -3 4)
                                            (sut/make-interval -4 -2)))))
  (testing "a divisor on both sides of zero"
    (is (thrown? Exception (sut/div-interval (sut/make-interval 1 1)
                                             (sut/make-interval -1 2)))))
  (testing "a divisor that ends at zero"
    (is (thrown? Exception (sut/div-interval (sut/make-interval 1.0 2.0)
                                             (sut/make-interval 0.0 2.0))))))

(deftest width-test
  (testing "[2,6] has width 2"
    (is (close? 2.0 (sut/width (sut/make-interval 2 6)))))
  (testing "[0,0] has width 0"
    (is (close? 0.0 (sut/width (sut/make-interval 0 0)))))
  (testing "[-3,3] has width 3"
    (is (close? 3.0 (sut/width (sut/make-interval -3 3))))))

(deftest contains-zero-test
  (testing "[2,5] does not contain zero"
    (is (false? (sut/contains-zero? (sut/make-interval 2 5)))))
  (testing "[-3,3] contains zero"
    (is (true? (sut/contains-zero? (sut/make-interval -3 3)))))
  (testing "[0,5] contains zero (boundary)"
    (is (true? (sut/contains-zero? (sut/make-interval 0 5)))))
  (testing "[-5,0] contains zero (boundary)"
    (is (true? (sut/contains-zero? (sut/make-interval -5 0)))))
  (testing "[-5,-1] does not contain zero"
    (is (false? (sut/contains-zero? (sut/make-interval -5 -1))))))
