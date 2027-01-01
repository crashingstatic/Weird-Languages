(ns clojure-course.polymorphism-and-protocols.ex-04-shape-protocol-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.polymorphism-and-protocols.ex-04-shape-protocol :as sut]))

(use-fixtures :each (timeout-after 10000))

(defn- approx= [expected actual]
  (< (Math/abs (- expected actual)) 0.001))

(deftest circle-test
  (testing "circle area and perimeter"
    (let [c (sut/->Circle 5)]
      (is (approx= 78.5398 (sut/area c)))
      (is (approx= 31.4159 (sut/perimeter c)))))
  (testing "unit circle"
    (let [c (sut/->Circle 1)]
      (is (approx= Math/PI (sut/area c)))
      (is (approx= (* 2 Math/PI) (sut/perimeter c))))))

(deftest rectangle-test
  (testing "rectangle area and perimeter"
    (let [r (sut/->Rectangle 3 4)]
      (is (= 12 (sut/area r)))
      (is (= 14 (sut/perimeter r)))))
  (testing "square"
    (let [r (sut/->Rectangle 5 5)]
      (is (= 25 (sut/area r)))
      (is (= 20 (sut/perimeter r))))))

(deftest composite-test
  (testing "composite shape sums areas and perimeters"
    (let [c (sut/->Circle 1)
          r (sut/->Rectangle 3 4)
          both (sut/make-composite [c r])]
      (is (approx= (+ Math/PI 12) (sut/area both)))
      (is (approx= (+ (* 2 Math/PI) 14) (sut/perimeter both)))))
  (testing "empty composite"
    (let [none (sut/make-composite [])]
      (is (= 0 (sut/area none)))
      (is (= 0 (sut/perimeter none))))))

(def ^:private yard
  "Somebody else's shape. It isn't a record, and nothing is known about it but these two."
  (reify sut/Shape
    (area [_] 50)
    (perimeter [_] 30)))

(deftest scale-test
  (testing "a rectangle"
    (let [r (sut/scale (sut/->Rectangle 3 4) 2)]
      (is (= 48 (sut/area r)))
      (is (= 28 (sut/perimeter r)))))
  (testing "a circle"
    (let [c (sut/scale (sut/->Circle 1) 3)]
      (is (approx= (* 9 Math/PI) (sut/area c)))
      (is (approx= (* 6 Math/PI) (sut/perimeter c)))))
  (testing "smaller than before"
    (is (= 3 (sut/area (sut/scale (sut/->Rectangle 3 4) 1/2)))))
  (testing "a shape that you've never seen"
    (is (= 450 (sut/area (sut/scale yard 3))))
    (is (= 90 (sut/perimeter (sut/scale yard 3)))))
  (testing "a composite, and a composite of scaled shapes"
    (let [shapes [(sut/->Rectangle 3 4) yard]]
      (is (= 248 (sut/area (sut/scale (sut/make-composite shapes) 2))))
      (is (= 88 (sut/perimeter (sut/scale (sut/make-composite shapes) 2))))
      (is (= 248 (sut/area (sut/make-composite (map #(sut/scale % 2) shapes)))))))
  (testing "scaled twice"
    (is (= 432 (sut/area (sut/scale (sut/scale (sut/->Rectangle 3 4) 2) 3))))))
