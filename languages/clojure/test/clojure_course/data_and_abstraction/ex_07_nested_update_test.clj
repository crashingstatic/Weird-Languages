(ns clojure-course.data-and-abstraction.ex-07-nested-update-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.data-and-abstraction.ex-07-nested-update :as sut]))

(use-fixtures :each (timeout-after 10000))

(def ^:private data
  {:red  {:alice {:goals 3 :assists 5}
          :bob   {:goals 1 :assists 2}}
   :blue {:carol {:goals 7 :assists 1}}})

(deftest my-update-in-test
  (testing "one key"
    (is (= {:a 2 :b 1} (sut/my-update-in {:a 1 :b 1} [:a] inc))))
  (testing "three levels down"
    (is (= 4 (get-in (sut/my-update-in data [:red :alice :goals] inc)
                     [:red :alice :goals]))))
  (testing "everything else stays"
    (is (= (assoc-in data [:red :alice :goals] 4)
           (sut/my-update-in data [:red :alice :goals] inc))))
  (testing "keys that aren't there are created"
    (is (= {:a {:b {:c [nil]}}} (sut/my-update-in {} [:a :b :c] vector))))
  (testing "keys can be anything"
    (is (= {"x" {1 :done}} (sut/my-update-in {"x" {1 :new}} ["x" 1] (constantly :done))))))

(deftest inc-stat-test
  (testing "increment goals"
    (is (= (assoc-in data [:red :alice :goals] 4)
           (sut/inc-stat data :red :alice :goals))))
  (testing "a stat that isn't there yet"
    (is (= 1 (get-in (sut/inc-stat data :red :bob :saves) [:red :bob :saves]))))
  (testing "a player who isn't there yet"
    (is (= 1 (get-in (sut/inc-stat data :blue :dave :goals) [:blue :dave :goals]))))
  (testing "no data at all"
    (is (= {:green {:frank {:goals 1}}} (sut/inc-stat {} :green :frank :goals)))))

(deftest add-player-test
  (testing "new player has zero stats"
    (is (= (assoc-in data [:red :eve] {:goals 0 :assists 0})
           (sut/add-player data :red :eve))))
  (testing "a player who's already there keeps their stats"
    (is (= data (sut/add-player data :red :alice))))
  (testing "add to new team"
    (is (= {:goals 0 :assists 0}
           (get-in (sut/add-player data :green :frank) [:green :frank])))))
