(ns clojure-course.data-and-abstraction.ex-01-person-map)

;; Maps are the default way to represent entities in Clojure.
;; No class definition needed — just data.
(def person {:name "Alice" :age 30 :email "alice@example.com"})

;; The default is for a key that's missing. {:name nil} has the key, and gives "Hello, !".
;; (:name p "stranger") does the same.
(defn greet [p]
  (str "Hello, " (get p :name "stranger") "!"))
