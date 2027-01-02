(ns clojure-course.building-a-language.ex-10-tiny-repl-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.building-a-language.ex-10-tiny-repl :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest one-line-test
  (testing "one expression"
    (is (= [[3]] (sut/run-session ["(+ 1 2)"])))
    (is (= [[30]] (sut/run-session ["(let ((x 10) (y 20)) (+ x y))"])))
    (is (= [[false]] (sut/run-session ["(> 1 2)"])))
    (is (= [["hello"]] (sut/run-session ["\"hello\""]))))
  (testing "several expressions"
    (is (= [[3 7]] (sut/run-session ["(+ 1 2) (+ 3 4)"])))
    (is (= [[1 2 3]] (sut/run-session ["1 2 3"]))))
  (testing "a value that's false or nil is shown as well"
    (is (= [[false 1 nil 2]] (sut/run-session ["false 1 (if false 1) 2"])))))

(deftest shared-environment-test
  (testing "later lines know what earlier ones defined"
    (is (= [[10] [15]] (sut/run-session ["(define x 10)" "(+ x 5)"]))))
  (testing "and so do later expressions on the same line"
    (is (= [[10 15]] (sut/run-session ["(define x 10) (+ x 5)"])))))

(deftest unfinished-line-test
  (testing "nothing is shown until the expression is complete"
    (is (= [[10] [] [15]] (sut/run-session ["(define x 10)" "(+ x" "5)"])))
    (is (= [[] [] [] [6]] (sut/run-session ["(+ 1" "(+ 2" "3" "))"]))))
  (testing "a complete expression, and the start of another"
    (is (= [[3] [7]] (sut/run-session ["(+ 1 2) (+ 3" "4)"]))))
  (testing "the end of an expression, and a whole one"
    (is (= [[] [3 7]] (sut/run-session ["(+ 1" "2) (+ 3 4)"]))))
  (testing "a quote waits for the next line too"
    (is (= [[] ['x]] (sut/run-session ["'" "x"]))))
  (testing "a parenthesis inside a string isn't one"
    (is (= [["("] [3]] (sut/run-session ["\"(\"" "(+ 1 2)"])))))

(deftest empty-line-test
  (testing "an empty line shows nothing"
    (is (= [[] [3] []] (sut/run-session ["" "(+ 1 2)" "  "]))))
  (testing "also in the middle of an expression"
    (is (= [[] [] [3]] (sut/run-session ["(+ 1" "" "2)"]))))
  (testing "no lines, nothing to show"
    (is (= [] (sut/run-session [])))))

(deftest once-test
  (testing "nothing is evaluated twice"
    (is (= [[1] [2] [2]]
           (sut/run-session ["(define x 1)" "(define x (+ x 1)) (+ x" "0)"])))))

(deftest mistake-in-the-program-test
  (testing "a mistake in the program is an error, and not half an expression"
    (is (thrown-with-msg? clojure.lang.ExceptionInfo #"Unbound variable"
                          (pr-str (sut/run-session ["(+ 1 2)" "(+ x 1)"]))))
    (is (thrown-with-msg? clojure.lang.ExceptionInfo #"Not a procedure"
                          (pr-str (sut/run-session ["(5 3)" "(+ 1 2)"]))))))

(deftest recursive-function-test
  (testing "define and call a recursive function"
    (is (= [120]
           (last (sut/run-session ["(define (fact n)"
                                   "  (if (= n 0)"
                                   "    1"
                                   "    (* n (fact (- n 1)))))"
                                   "(fact 5)"]))))))

(deftest procedures-test
  (testing "define and use a higher-order function"
    (is (= [7]
           (last (sut/run-session ["(define (twice f x) (f (f x)))"
                                   "(define (add1 x) (+ x 1))"
                                   "(twice add1 5)"])))))
  (testing "a procedure from a procedure"
    (is (= [15]
           (last (sut/run-session ["(define (make-adder n) (lambda (x) (+ n x)))"
                                   "(define add10 (make-adder 10))"
                                   "(add10 5)"])))))
  (testing "a small program in several steps"
    (is (= [25]
           (last (sut/run-session ["(define (square x) (* x x))"
                                   "(define (sum-of-squares a b) (+ (square a) (square b)))"
                                   "(sum-of-squares 3 4)"]))))))
