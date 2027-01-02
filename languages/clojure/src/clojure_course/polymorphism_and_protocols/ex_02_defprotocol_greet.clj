(ns clojure-course.polymorphism-and-protocols.ex-02-defprotocol-greet)

(def ^:private ___ nil)

(defprotocol Greetable
  (greet [this]))

;; TASK: Fill in the ___. The fields of a record are in scope in its methods, so `name` is the
;; person's name here.
(defrecord Person [name]
  Greetable
  (greet [this] ___))

;; `greet` must also work on a plain string and on nil.
