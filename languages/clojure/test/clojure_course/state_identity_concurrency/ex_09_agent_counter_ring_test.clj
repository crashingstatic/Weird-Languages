(ns clojure-course.state-identity-concurrency.ex-09-agent-counter-ring-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.state-identity-concurrency.ex-09-agent-counter-ring :as sut]))

(use-fixtures :each (timeout-after 10000))

(defn- run-ring
  "What the counter and the agents say after one token."
  [n hops]
  (let [counter (atom 0)
        ring    (sut/make-ring n counter)]
    (sut/start-token ring hops)
    {:counter @counter, :visits (sut/visits ring)}))

(deftest small-rings-test
  (testing "once around"
    (is (= {:counter 3, :visits [1 1 1]} (run-ring 3 3))))
  (testing "the token stops in the middle"
    (is (= {:counter 5, :visits [2 2 1]} (run-ring 3 5))))
  (testing "fewer stops than agents"
    (is (= {:counter 2, :visits [1 1 0 0]} (run-ring 4 2))))
  (testing "a ring of one"
    (is (= {:counter 5, :visits [5]} (run-ring 1 5))))
  (testing "zero hops"
    (is (= {:counter 0, :visits [0 0 0]} (run-ring 3 0))))
  (testing "ten agents, 1,004 stops"
    (is (= {:counter 1004, :visits [101 101 101 101 100 100 100 100 100 100]} (run-ring 10 1004)))))

(deftest second-token-test
  (testing "a second token starts at the first agent again, and the visits add up"
    (let [counter (atom 0)
          ring    (sut/make-ring 3 counter)]
      (sut/start-token ring 4)
      (sut/start-token ring 2)
      (is (= 6 @counter))
      (is (= [3 2 1] (sut/visits ring))))))

(deftest agents-do-the-work-test
  (testing "whoever has the token does the counting, and the token goes around"
    (let [stops   (atom [])
          ;; While an agent runs an action, *agent* is that agent. Everywhere else it's nil.
          counter (add-watch (atom 0) :stops (fn [_ _ _ _] (swap! stops conj *agent*)))]
      (sut/start-token (sut/make-ring 3 counter) 7)
      (is (not-any? nil? @stops) "the counter changed outside of an agent")
      (is (= 3 (count (distinct @stops))))
      (is (= (take 7 (cycle (take 3 @stops))) @stops)))))

(deftest at-rest-test
  (testing "when start-token returns, every agent has counted its last visit"
    (is (= {[2 2 1] 2000}
           (frequencies (repeatedly 2000 #(:visits (run-ring 3 5))))))))
