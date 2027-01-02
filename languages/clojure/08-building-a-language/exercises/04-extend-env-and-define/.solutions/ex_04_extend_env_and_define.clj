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

;; Copying the outer names into one new map would pass most of the tests. But then the inner environment
;; would know only what was defined before it was made. A recursive function needs more than that: it calls
;; itself by a name that gets its value after the function exists. The outer frames here are shared, not
;; copied, so everybody sees what's defined later.
(defn extend-env
  [env names values]
  (cons (atom (zipmap names values)) env))

(defn define-var!
  [env var-name value]
  (swap! (first env) assoc var-name value)
  value)
