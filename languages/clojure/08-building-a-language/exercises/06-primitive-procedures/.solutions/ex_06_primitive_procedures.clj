(ns clojure-course.building-a-language.ex-06-primitive-procedures)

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

;; === PROVIDED: eval ===

(declare tiny-eval)

(defn- self-evaluating? [exp]
  (or (number? exp) (string? exp) (boolean? exp) (nil? exp)))

(def ^:private primitives
  {"+" +, "-" -, "*" *, "/" /, "=" =, "<" <, ">" >, "not" not})

(defn make-global-env []
  (extend-env () (keys primitives)
              (map (fn [f] {:type :primitive :fn f}) (vals primitives))))

(defn apply-primitive [proc args]
  (apply (:fn proc) args))

;; `and` can't be in the table. A primitive gets its arguments evaluated, and then it's too late to skip
;; one. So it's a special form, and `tiny-eval` has to know about it.
(defn- eval-and [exps env]
  (if (empty? exps)
    true
    (let [value (tiny-eval (first exps) env)]
      (if (and value (seq (rest exps)))
        (recur (rest exps) env)
        value))))

;; === The eval dispatch, with one new line for `and` ===

(defn tiny-eval [exp env]
  (cond
    (self-evaluating? exp) exp
    (symbol? exp) (lookup-var env (name exp))
    (seq? exp)
    (let [tag (first exp)]
      (cond
        (= tag 'quote) (second exp)
        (= tag 'if) (if (tiny-eval (nth exp 1) env)
                      (tiny-eval (nth exp 2) env)
                      (when (seq (drop 3 exp))
                        (tiny-eval (nth exp 3) env)))
        (= tag 'and) (eval-and (rest exp) env)
        (= tag 'define) (define-var! env (name (second exp)) (tiny-eval (nth exp 2) env))
        :else
        (let [proc (tiny-eval (first exp) env)
              args (mapv #(tiny-eval % env) (rest exp))]
          (if (= (:type proc) :primitive)
            (apply-primitive proc args)
            (throw (ex-info "Not a procedure" {:proc proc}))))))
    :else (throw (ex-info (str "Unknown expression: " (pr-str exp)) {:exp exp}))))
