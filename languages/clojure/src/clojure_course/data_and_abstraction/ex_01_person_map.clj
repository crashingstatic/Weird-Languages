(ns clojure-course.data-and-abstraction.ex-01-person-map)

(def ^:private ___ nil) ;; placeholder — do not modify this line

;; TASK: Define `person` as a map with :name, :age, and :email.
(def person ___)

;; TASK: Return "Hello, <name>!" for a person with a name, and "Hello, stranger!" for
;; one without. Don't use `if`, `cond` or `or`.
(defn greet [p]
  (str "Hello, " ___ "!"))
