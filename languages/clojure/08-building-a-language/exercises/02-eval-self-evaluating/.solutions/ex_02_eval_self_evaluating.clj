(ns clojure-course.building-a-language.ex-02-eval-self-evaluating)

;; `nil` is the one that's easy to forget, because it isn't a number, a string or a boolean. The empty list
;; is equal to its own value in Clojure as well. In Tiny it's a call without a procedure, so it isn't here.
(defn self-evaluating? [exp]
  (or (number? exp) (string? exp) (boolean? exp) (nil? exp)))

(defn tiny-eval [exp]
  (cond
    (self-evaluating? exp) exp
    :else (throw (ex-info (str "Cannot evaluate: " (pr-str exp)) {:exp exp}))))
