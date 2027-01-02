(ns clojure-course.state-identity-concurrency.ex-07-memoize-with-atom-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.state-identity-concurrency.ex-07-memoize-with-atom :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest basic-memoize-test
  (testing "returns correct results"
    (let [f (sut/memoize-with-atom +)]
      (is (= 3 (f 1 2)))
      (is (= 7 (f 3 4)))))
  (testing "caches results — function called only once per unique args"
    (let [call-count (atom 0)
          f (sut/memoize-with-atom
              (fn [x]
                (swap! call-count inc)
                (* x x)))]
      (is (= 4 (f 2)))
      (is (= 4 (f 2)))
      (is (= 4 (f 2)))
      (is (= 1 @call-count))
      (is (= 9 (f 3)))
      (is (= 2 @call-count)))))

(deftest nil-result-test
  (testing "caches nil results correctly"
    (let [call-count (atom 0)
          f (sut/memoize-with-atom
              (fn [_]
                (swap! call-count inc)
                nil))]
      (is (nil? (f :x)))
      (is (nil? (f :x)))
      (is (= 1 @call-count)))))

(deftest multi-arity-test
  (testing "different arities are cached separately"
    (let [f (sut/memoize-with-atom (fn [& args] (apply + args)))]
      (is (= 1 (f 1)))
      (is (= 3 (f 1 2)))
      (is (= 6 (f 1 2 3))))))

(deftest many-threads-test
  (testing "twenty threads ask the same question at once, and f runs once"
    (let [call-count (atom 0)
          f (sut/memoize-with-atom
              (fn [x]
                (swap! call-count inc)
                (Thread/sleep 200)
                (* x x)))
          start   (promise)
          answers (doall (for [_ (range 20)] (future @start (f 7))))]
      (deliver start true)
      (is (= (repeat 20 49) (map #(deref % 5000 :no-answer) answers)))
      (is (= 1 @call-count))))
  (testing "while f works on one question, a different one isn't held up"
    (let [fast-is-done (promise)
          f (sut/memoize-with-atom
              (fn [question]
                (case question
                  ;; :slow gives up after 2 seconds if :fast can't get through.
                  :slow (deref fast-is-done 2000 :held-up)
                  :fast (deliver fast-is-done :got-through))))
          slow (future (f :slow))]
      (Thread/sleep 100)
      (f :fast)
      (is (= :got-through (deref slow 5000 :no-answer))))))
