(ns clojure-course.macros-and-code-as-data.ex-09-state-machine-dsl-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.macros-and-code-as-data.ex-09-state-machine-dsl :as sut]))

(use-fixtures :each (timeout-after 10000))

(sut/defstate-machine turnstile
  {:locked   {:coin :unlocked}
   :unlocked {:push :locked}})

(sut/defstate-machine traffic-light
  {:red    {:next :green}
   :green  {:next :yellow}
   :yellow {:next :red}})

(deftest turnstile-test
  (testing "basic transitions"
    (is (= :unlocked (turnstile :locked [:coin])))
    (is (= :locked (turnstile :unlocked [:push]))))
  (testing "sequence of events"
    (is (= :locked (turnstile :locked [:coin :push])))
    (is (= :unlocked (turnstile :locked [:coin :push :coin]))))
  (testing "unknown event stays in same state"
    (is (= :locked (turnstile :locked [:push])))
    (is (= :unlocked (turnstile :locked [:push :coin :kick :coin])))))

(deftest traffic-light-test
  (testing "full cycle"
    (is (= :green (traffic-light :red [:next])))
    (is (= :yellow (traffic-light :red [:next :next])))
    (is (= :red (traffic-light :red [:next :next :next]))))
  (testing "no events"
    (is (= :red (traffic-light :red [])))))

(deftest empty-events-test
  (testing "empty events returns initial state"
    (is (= :locked (turnstile :locked [])))))

(defn- complaint
  "What the macro says about this table, or nil if it takes it."
  [table]
  (try (macroexpand-1 (list `sut/defstate-machine 'a-machine table))
       nil
       ;; Clojure wraps an exception from a macro in one of its own.
       (catch Throwable t
         (apply str (keep ex-message (take-while some? (iterate ex-cause t)))))))

(deftest typo-test
  (testing "a table that leads to a state without a row is rejected before it runs"
    (is (re-find #":of\b" (str (complaint '{:on {:push :of}, :off {:push :on}}))))
    (is (re-find #":unlockd\b" (str (complaint '{:locked   {:coin :unlockd, :push :locked}
                                                 :unlocked {:push :locked}})))))
  (testing "a table without typos is fine, also one with a state that never changes"
    (is (nil? (complaint '{:on {:push :off}, :off {:push :on}})))
    (is (nil? (complaint '{:alive {:shoot :dead}, :dead {}})))))
