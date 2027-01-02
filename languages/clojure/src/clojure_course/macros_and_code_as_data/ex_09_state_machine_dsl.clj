(ns clojure-course.macros-and-code-as-data.ex-09-state-machine-dsl)

;; (defstate-machine turnstile
;;   {:locked   {:coin :unlocked}
;;    :unlocked {:push :locked}})
;;
;; defines a function `turnstile` that takes a state and a sequence of events, and gives the state after
;; all of them. A table that leads to a state without a row is rejected before the program runs.

(defmacro defstate-machine [name table]
  `(defn ~name [& ~'_] nil))
