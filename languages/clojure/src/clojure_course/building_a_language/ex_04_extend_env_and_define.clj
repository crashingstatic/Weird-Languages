(ns clojure-course.building-a-language.ex-04-extend-env-and-define)

;; === PROVIDED ===

(defn lookup-var [env var-name]
  (cond
    (empty? env)
    (throw (ex-info (str "Unbound variable: " var-name) {:var var-name}))
    (contains? @(first env) var-name)
    (get @(first env) var-name)
    :else
    (recur (rest env) var-name)))

;; TASK: Implement extend-env and define-var!.

(defn extend-env
  "An environment like env, with new names in it. They hide older ones of the same name."
  [env names values]
  (throw (ex-info "not implemented" {})))

(defn define-var!
  "Adds a name to env itself, or changes it there, and gives the value. Never touches the environments
   around it."
  [env var-name value]
  (throw (ex-info "not implemented" {})))
