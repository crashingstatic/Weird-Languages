(ns clojure-course.state-identity-concurrency.ex-03-agent-logger-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.state-identity-concurrency.ex-03-agent-logger :as sut]))

(use-fixtures :each (timeout-after 10000))

(defn- keep-busy
  "Gives the logger something slow to do first, so the messages after it have to wait."
  [logger]
  (send logger (fn [log] (Thread/sleep 200) log)))

(deftest make-logger-test
  (testing "new logger starts empty"
    (is (= [] (sut/get-logs (sut/make-logger))))))

(deftest log-message-test
  (testing "one message"
    (let [logger (sut/make-logger)]
      (sut/log-message logger "hello")
      (is (= ["hello"] (sut/get-logs logger)))))
  (testing "a busy logger still gives every message, in order"
    (let [logger (sut/make-logger)]
      (keep-busy logger)
      (sut/log-message logger "a")
      (sut/log-message logger "b")
      (sut/log-message logger "c")
      (is (= ["a" "b" "c"] (sut/get-logs logger)))))
  (testing "reading the log doesn't change it"
    (let [logger (sut/make-logger)]
      (sut/log-message logger "a")
      (sut/get-logs logger)
      (sut/log-message logger "b")
      (is (= ["a" "b"] (sut/get-logs logger))))))

(deftest independent-loggers-test
  (testing "loggers are independent"
    (let [l1 (sut/make-logger)
          l2 (sut/make-logger)]
      (sut/log-message l1 "x")
      (sut/log-message l2 "y")
      (is (= ["x"] (sut/get-logs l1)))
      (is (= ["y"] (sut/get-logs l2))))))
