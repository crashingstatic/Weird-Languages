(ns clojure-course.building-a-language.ex-05-if-and-quote)

;; === PROVIDED: environment ===

(defn lookup-var [env var-name]
  (cond
    (empty? env)
    (throw (ex-info (str "Unbound variable: " var-name) {:var var-name}))
    (contains? @(first env) var-name)
    (get @(first env) var-name)
    :else
    (recur (rest env) var-name)))

(defn extend-env [env names values]
  (cons (atom (zipmap names values)) env))

(defn define-var! [env var-name value]
  (swap! (first env) assoc var-name value)
  value)

;; === PROVIDED: minimal eval ===

(declare tiny-eval)

(defn- self-evaluating? [exp]
  (or (number? exp) (string? exp) (boolean? exp) (nil? exp)))

(defn eval-quote [[_ datum] _env]
  datum)

;; Tiny's `if` borrows Clojure's: whether a branch is evaluated depends on whether this function calls
;; `tiny-eval` on it. A procedure would get both answers ready-made, as `unless-fn` did in exercise 07/02.
;; A missing `else` is nil here, and nil evaluates to itself.
(defn eval-if [[_ test then else] env]
  (if (tiny-eval test env)
    (tiny-eval then env)
    (tiny-eval else env)))

;; === PROVIDED: eval dispatch ===

(defn tiny-eval [exp env]
  (cond
    (self-evaluating? exp) exp
    (symbol? exp) (lookup-var env (name exp))
    (seq? exp)
    (let [tag (first exp)]
      (cond
        (= tag 'quote) (eval-quote exp env)
        (= tag 'if) (eval-if exp env)
        (= tag 'define) (define-var! env (name (second exp)) (tiny-eval (nth exp 2) env))
        :else (throw (ex-info (str "Unknown form: " tag) {:exp exp}))))
    :else (throw (ex-info (str "Unknown expression: " (pr-str exp)) {:exp exp}))))
