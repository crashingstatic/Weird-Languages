(ns clojure-course.polymorphism-and-protocols.ex-05-animal-multimethods)

(derive ::cat ::mammal)
(derive ::dog ::mammal)
(derive ::sparrow ::bird)
(derive ::parrot ::bird)
(derive ::penguin ::bird)
(derive ::mammal ::animal)
(derive ::bird ::animal)

(defmulti sound :species)
(defmethod sound ::cat [_] "meow")
(defmethod sound ::dog [_] "woof")
(defmethod sound ::sparrow [_] "chirp")
(defmethod sound ::parrot [_] "squawk")
(defmethod sound ::penguin [_] "honk")

;; Three methods for five species, and for every species to come. If several fit, the closest one wins,
;; so penguins walk. This is inheritance, but nothing here is a class: the tree is made of keywords,
;; and anybody can hang something on it.
(defmulti locomotion :species)
(defmethod locomotion ::mammal [_] "walk")
(defmethod locomotion ::bird [_] "fly")
(defmethod locomotion ::penguin [_] "walk")

(defn describe [animal]
  (str (:name animal) " the " (name (:species animal)) " says " (sound animal)))
