(ns clojure-course.macros-and-code-as-data.ex-07-cond-thread-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.macros-and-code-as-data.ex-07-cond-thread :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest basic-threading-test
  (testing "threads through truthy conditions"
    (is (= 3 (sut/my-cond-> 1
               true (+ 1)
               true (+ 1))))))

(deftest skips-falsy-test
  (testing "skips forms with falsy conditions"
    (is (= 2 (sut/my-cond-> 1
               true (+ 1)
               false (+ 100)))))
  (testing "goes on after a falsy condition"
    (is (= 3 (sut/my-cond-> 1
               true (+ 1)
               false (* 100)
               true (+ 1))))
    (is (= 3 (sut/my-cond-> 1
               false (* 100)
               nil (* 100)
               true (+ 2))))))

(deftest all-falsy-test
  (testing "returns initial value when all conditions falsy"
    (is (= 1 (sut/my-cond-> 1
               false (+ 10)
               nil (+ 20))))))

(deftest map-threading-test
  (testing "works with map operations"
    (is (= {:a 1 :b 2}
           (sut/my-cond-> {}
             true (assoc :a 1)
             true (assoc :b 2)
             false (assoc :c 3))))))

(deftest no-clauses-test
  (testing "no clauses returns the value"
    (is (= 42 (sut/my-cond-> 42)))))

(deftest runs-once-test
  (testing "the value, each test and each form run once"
    (let [runs  (atom [])
          note! (fn [what answer] (swap! runs conj what) answer)]
      (is (= 11 (sut/my-cond-> (note! :value 1)
                  (note! :test-1 true)  (+ (note! :form-1 10))
                  (note! :test-2 false) (+ (note! :form-2 100)))))
      (is (= {:value 1, :test-1 1, :form-1 1, :test-2 1} (frequencies @runs))))))

(deftest many-steps-test
  (testing "13 steps, which is only a page of code if no step is copied"
    ;; `eval` compiles this while the test runs. Otherwise a macro that makes too much code would keep
    ;; the whole file from loading.
    (is (= 13 (eval (list* `sut/my-cond-> 0 (mapcat identity (repeat 13 [true `inc]))))))))
