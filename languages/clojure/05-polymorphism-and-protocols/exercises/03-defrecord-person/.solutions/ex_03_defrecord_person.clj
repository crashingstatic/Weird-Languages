(ns clojure-course.polymorphism-and-protocols.ex-03-defrecord-person)

(defprotocol Describable
  (describe [this]))

(defrecord Employee [name role salary]
  Describable
  (describe [this]
    (str (or name "Someone") " (" role ") earns $" salary)))

;; `(dissoc employee :name)` looks right, and `:name` is `nil` afterwards too. But an Employee has a
;; name by definition, so what's left isn't an Employee any more. It's a plain map, and a plain map
;; doesn't implement the protocol. `assoc` changes a value and keeps the type.
(defn anonymize [employee]
  (assoc employee :name nil))
