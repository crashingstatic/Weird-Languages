(ns clojure-course.polymorphism-and-protocols.ex-05-animal-multimethods-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.polymorphism-and-protocols.ex-05-animal-multimethods :as sut]))

(use-fixtures :each (timeout-after 10000))

(deftest sound-test
  (testing "each species has a specific sound"
    (is (= "meow" (sut/sound {:species ::sut/cat :name "Whiskers"})))
    (is (= "woof" (sut/sound {:species ::sut/dog :name "Rex"})))
    (is (= "chirp" (sut/sound {:species ::sut/sparrow :name "Tweety"})))
    (is (= "squawk" (sut/sound {:species ::sut/parrot :name "Polly"})))
    (is (= "honk" (sut/sound {:species ::sut/penguin :name "Pingu"})))))

(deftest locomotion-test
  (testing "mammals walk, birds fly"
    (is (= "walk" (sut/locomotion {:species ::sut/cat :name "Whiskers"})))
    (is (= "walk" (sut/locomotion {:species ::sut/dog :name "Rex"})))
    (is (= "fly" (sut/locomotion {:species ::sut/sparrow :name "Tweety"})))
    (is (= "fly" (sut/locomotion {:species ::sut/parrot :name "Polly"}))))
  (testing "penguins are birds, and they walk"
    (is (isa? ::sut/penguin ::sut/bird))
    (is (= "walk" (sut/locomotion {:species ::sut/penguin :name "Pingu"})))))

(deftest new-species-test
  (testing "a species that is a kind of dog"
    (derive ::wolf ::sut/dog)
    (is (= "woof" (sut/sound {:species ::wolf :name "Akela"})))
    (is (= "walk" (sut/locomotion {:species ::wolf :name "Akela"}))))
  (testing "a species that is a kind of penguin"
    (derive ::emperor ::sut/penguin)
    (is (= "Mumble the emperor says honk" (sut/describe {:species ::emperor :name "Mumble"})))
    (is (= "walk" (sut/locomotion {:species ::emperor :name "Mumble"}))))
  (testing "a mammal without a sound of its own still walks"
    (derive ::giraffe ::sut/mammal)
    (is (= "walk" (sut/locomotion {:species ::giraffe :name "Gerald"})))))

(deftest describe-test
  (testing "describe combines name, species, and sound"
    (is (= "Whiskers the cat says meow"
           (sut/describe {:species ::sut/cat :name "Whiskers"})))
    (is (= "Rex the dog says woof"
           (sut/describe {:species ::sut/dog :name "Rex"})))))

(deftest hierarchy-test
  (testing "isa? relationships hold"
    (is (isa? ::sut/cat ::sut/mammal))
    (is (isa? ::sut/dog ::sut/mammal))
    (is (isa? ::sut/sparrow ::sut/bird))
    (is (isa? ::sut/parrot ::sut/bird))
    (is (isa? ::sut/mammal ::sut/animal))
    (is (isa? ::sut/bird ::sut/animal))
    (is (isa? ::sut/cat ::sut/animal))))
