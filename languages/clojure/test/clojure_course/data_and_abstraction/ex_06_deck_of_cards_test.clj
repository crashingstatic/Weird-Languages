(ns clojure-course.data-and-abstraction.ex-06-deck-of-cards-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.data-and-abstraction.ex-06-deck-of-cards :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest make-deck-test
  (testing "52 cards"
    (is (= 52 (count (sut/make-deck)))))
  (testing "all unique"
    (is (= 52 (count (set (sut/make-deck))))))
  (testing "13 of each suit"
    (let [deck (sut/make-deck)]
      (doseq [suit [:hearts :diamonds :clubs :spades]]
        (is (= 13 (count (filter #(= suit (:suit %)) deck)))))))
  (testing "ranks 1-13 in each suit"
    (let [deck (sut/make-deck)]
      (doseq [suit [:hearts :diamonds :clubs :spades]]
        (is (= (set (range 1 14))
               (set (map :rank (filter #(= suit (:suit %)) deck)))))))))

(deftest deal-test
  (testing "deal 5 from 52"
    (let [deck (sut/make-deck)
          [hand remaining] (sut/deal deck 5)]
      (is (= 5 (count hand)))
      (is (= 47 (count remaining)))))
  (testing "deal 0"
    (let [[hand remaining] (sut/deal (sut/make-deck) 0)]
      (is (= 0 (count hand)))
      (is (= 52 (count remaining)))))
  (testing "the hand comes from the top, and nothing changes its place"
    (is (= [[:a :b] [:c :d :e]] (sut/deal [:a :b :c :d :e] 2))))
  (testing "fewer cards than asked for"
    (is (= [[:a] []] (sut/deal [:a] 5)))))

(deftest cards-of-suit-test
  (testing "13 hearts"
    (is (= 13 (count (sut/cards-of-suit (sut/make-deck) :hearts)))))
  (testing "all returned cards match suit"
    (let [clubs (sut/cards-of-suit (sut/make-deck) :clubs)]
      (is (every? #(= :clubs (:suit %)) clubs))))
  (testing "empty deck returns empty"
    (is (= [] (sut/cards-of-suit [] :hearts)))))

(deftest missing-cards-test
  (testing "a full deck"
    (is (= #{} (sut/missing-cards (sut/make-deck)))))
  (testing "two cards are gone"
    (is (= #{{:suit :hearts :rank 1} {:suit :spades :rank 13}}
           (sut/missing-cards (remove #{{:suit :hearts :rank 1} {:suit :spades :rank 13}}
                                      (sut/make-deck))))))
  (testing "a deck in another order, with a card that's there twice"
    (is (= #{{:suit :clubs :rank 7}}
           (sut/missing-cards (cons {:rank 1 :suit :hearts}
                                    (remove #{{:suit :clubs :rank 7}}
                                            (reverse (sut/make-deck))))))))
  (testing "no cards at all"
    (is (= (set (sut/make-deck)) (sut/missing-cards [])))))
