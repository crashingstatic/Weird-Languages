(ns clojure-course.macros-and-code-as-data.ex-10-when-not-to-write-a-macro-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure.string :as str]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.macros-and-code-as-data.ex-10-when-not-to-write-a-macro :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest apply-transforms-basic-test
  (testing "applies a sequence of functions to a value"
    (is (= 4 (sut/apply-transforms 1 [inc inc inc])))
    (is (= 10 (sut/apply-transforms 5 [#(* % 2)]))))
  (testing "the first function goes first"
    (is (= 20 (sut/apply-transforms 1 [inc #(* % 10)])))
    (is (= 11 (sut/apply-transforms 1 [#(* % 10) inc])))))

(deftest apply-transforms-empty-test
  (testing "empty transforms returns the value"
    (is (= 42 (sut/apply-transforms 42 [])))))

(deftest apply-transforms-runtime-test
  (testing "works with runtime-computed transform sequences"
    (let [fns (map (fn [_] inc) (range 5))]
      (is (= 5 (sut/apply-transforms 0 fns))))))

(deftest apply-transforms-string-test
  (testing "works with string transforms"
    (is (= "HELLO!" (sut/apply-transforms "hello"
                       [str/upper-case
                        #(str % "!")])))))

(defn- call
  "Calls `f`, a function or a macro, with failing-args as its code."
  [f]
  (binding [*ns* (the-ns 'clojure-course.macros-and-code-as-data.ex-10-when-not-to-write-a-macro)]
    (eval (cons f sut/failing-args))))

(deftest failing-args-test
  (let [right (call `sut/apply-transforms)]
    (testing "the function has an answer, and gives the same one again"
      (is (= right (call `sut/apply-transforms))))
    (testing "the macro throws, or gives something else"
      (is (not= right (try (call `sut/apply-transforms-macro)
                           (catch Throwable _ ::threw)))))))
