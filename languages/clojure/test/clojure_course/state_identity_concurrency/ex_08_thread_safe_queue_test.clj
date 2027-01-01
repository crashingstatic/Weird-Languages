(ns clojure-course.state-identity-concurrency.ex-08-thread-safe-queue-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.state-identity-concurrency.ex-08-thread-safe-queue :as sut]))

(use-fixtures :each (timeout-after 20000))

(defn- answer
  "What a future gives within 5 seconds, or :still-waiting."
  [fut]
  (deref fut 5000 :still-waiting))

(deftest one-thread-test
  (testing "a new queue is empty"
    (is (= 0 (sut/queue-size (sut/make-queue)))))
  (testing "first in, first out"
    (let [q (sut/make-queue)]
      (run! #(sut/enqueue q %) [:a :b :c])
      (is (= 3 (sut/queue-size q)))
      (is (= :a (sut/dequeue q)))
      (is (= 2 (sut/queue-size q)))
      (sut/enqueue q :d)
      (is (= [:b :c :d] [(sut/dequeue q) (sut/dequeue q) (sut/dequeue q)]))
      (is (= 0 (sut/queue-size q)))))
  (testing "false is an item like any other"
    (let [q (sut/make-queue)]
      (sut/enqueue q false)
      (is (= 1 (sut/queue-size q)))
      (is (false? (sut/dequeue q))))))

(deftest waiting-test
  (testing "dequeue waits for an item that comes later"
    (let [q     (sut/make-queue)
          taker (future (sut/dequeue q))]
      (Thread/sleep 100)
      (is (not (realized? taker)) "the queue is empty, so dequeue has nothing to return yet")
      (sut/enqueue q :late)
      (is (= :late (answer taker)))
      (is (= 0 (sut/queue-size q)) "the item is taken")))
  (testing "whoever has waited longest is served first"
    (let [q      (sut/make-queue)
          takers (vec (for [_ (range 3)]
                        (let [taker (future (sut/dequeue q))]
                          (Thread/sleep 100)
                          taker)))]
      (run! #(sut/enqueue q %) [:first :second :third])
      (is (= [:first :second :third] (mapv answer takers))))))

;; A load test finds a gap between two steps only now and then. These tests find it every time. An atom
;; runs its validator inside every update, just before the new value goes in. So the validator can let
;; somebody else in at the worst moment.
(defn- before-update!
  "Opens the delay `rival` on another thread just before the nth update of the queue from now on."
  [q n rival]
  (let [updates (atom -1)]                ; set-validator! runs the validator once by itself
    (set-validator! q (fn [_]
                        (when (= n (swap! updates inc))
                          (deref (future @rival) 1000 nil))
                        true))))

(deftest worst-moment-test
  (testing "an item arrives while dequeue is still deciding that there's none"
    (doseq [n [1 2]]
      (let [q       (sut/make-queue)
            arrived (promise)
            arrival (delay (sut/enqueue q :item) (deliver arrived true))]
        (before-update! q n arrival)
        (let [taker (future (sut/dequeue q))]
          (deref arrived 500 nil)
          (set-validator! q nil)
          @arrival                        ; now, if dequeue made fewer than n updates
          (is (= :item (answer taker)))))))
  (testing "two callers take an item at the same moment"
    (let [q     (sut/make-queue)
          rival (delay (sut/dequeue q))]
      (run! #(sut/enqueue q %) [:a :b])
      (before-update! q 1 rival)
      (let [mine (sut/dequeue q)]
        (is (= #{:a :b} (set [mine @rival]))))))
  (testing "two items arrive at the same moment, and one caller is waiting"
    (let [q     (sut/make-queue)
          taker (future (sut/dequeue q))
          rival (delay (sut/enqueue q :b))]
      (Thread/sleep 100)
      (before-update! q 1 rival)
      (sut/enqueue q :a)
      @rival
      (is (= #{:a :b} (set [(answer taker) (answer (future (sut/dequeue q)))]))))))

(deftest many-threads-test
  (testing "four threads add 2,000 items each, and four take them: nothing is lost or taken twice"
    (let [q      (sut/make-queue)
          takers (vec (for [_ (range 4)]
                        (future (vec (repeatedly 2000 #(sut/dequeue q))))))]
      (dotimes [i 4]
        (future (dotimes [n 2000] (sut/enqueue q (+ (* i 2000) n)))))
      (let [taken (mapv answer takers)]
        (is (not-any? #{:still-waiting} taken))
        (when (every? vector? taken)
          (is (= (range 8000) (sort (apply concat taken)))))))))
