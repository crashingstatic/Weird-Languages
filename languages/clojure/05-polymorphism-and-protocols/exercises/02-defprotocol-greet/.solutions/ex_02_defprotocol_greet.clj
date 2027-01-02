(ns clojure-course.polymorphism-and-protocols.ex-02-defprotocol-greet)

(defprotocol Greetable
  (greet [this]))

(defrecord Person [name]
  Greetable
  (greet [this] (str "Hello, " name "!")))

;; Two types that were finished long before this protocol. They join from here, and only for `greet`:
;; nobody's `String` changes. `nil` is a type like any other, so a missing value needs no check in
;; each function. Extending `Object` would be shorter, but then numbers would get a greeting as well.
(extend-protocol Greetable
  String
  (greet [this] (str "Hello, " this "!"))

  nil
  (greet [_] "Hello, whoever you are!"))
