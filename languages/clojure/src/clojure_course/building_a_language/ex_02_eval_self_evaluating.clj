(ns clojure-course.building-a-language.ex-02-eval-self-evaluating)

(def ^:private ___ nil)

;; TASK: Fill in each ___.

;; Is exp a value that evaluates to itself? true or false.
(defn self-evaluating? [exp]
  ___)

(defn tiny-eval [exp]
  (cond
    (self-evaluating? exp) ___
    :else (throw (ex-info (str "Cannot evaluate: " (pr-str exp)) {:exp exp}))))
