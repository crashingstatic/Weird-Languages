(ns clojure-course.polymorphism-and-protocols.ex-03-defrecord-person)

;; TASK: Fill in each ___.

(def ^:private ___ nil)

(defprotocol Describable
  (describe [this]))

(defrecord Employee [name role salary]
  Describable
  (describe [this] ___))

;; The same employee without a name. `describe` must still work on it.
(defn anonymize [employee]
  ___)
