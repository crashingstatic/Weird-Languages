(ns clojure-course.building-a-language.ex-09-closures-and-lexical-scope
  (:require [clojure.pprint :as pprint]))

;; A complete evaluator, with one mistake.

;; --- Environment ---

;; A frame can end up inside itself, and then printing it would never end. So it prints as #<frame>.
;; `print-method` is a multimethod that looks at `:type` in the metadata.
(defn- frame [bindings]
  (atom bindings :meta {:type ::frame}))
(defmethod print-method ::frame [_ ^java.io.Writer out] (.write out "#<frame>"))
(defmethod pprint/simple-dispatch clojure.lang.Atom [a] (pr a))

(defn lookup-var [env var-name]
  (cond
    (empty? env)
    (throw (ex-info (str "Unbound variable: " var-name) {:var var-name}))
    (contains? @(first env) var-name)
    (get @(first env) var-name)
    :else
    (recur (rest env) var-name)))

(defn extend-env [env names values]
  (cons (frame (zipmap names values)) env))

(defn define-var! [env var-name value]
  (swap! (first env) assoc var-name value)
  value)

(defn make-global-env []
  (list (frame {"+" {:type :primitive :fn +}
                "-" {:type :primitive :fn -}
                "*" {:type :primitive :fn *}
                "/" {:type :primitive :fn /}
                "=" {:type :primitive :fn =}
                "<" {:type :primitive :fn <}
                ">" {:type :primitive :fn >}
                "not" {:type :primitive :fn not}
                "list" {:type :primitive :fn list}
                "cons" {:type :primitive :fn cons}
                "car" {:type :primitive :fn first}
                "cdr" {:type :primitive :fn rest}
                "null?" {:type :primitive :fn empty?}})))

;; --- Eval / Apply ---

(declare tiny-eval)

(defn- self-evaluating? [exp]
  (or (number? exp) (string? exp) (boolean? exp) (nil? exp)))

(defn- eval-sequence [exps env]
  (cond
    (empty? exps) nil
    (empty? (rest exps)) (tiny-eval (first exps) env)
    :else (do (tiny-eval (first exps) env)
              (recur (rest exps) env))))

(defn- eval-and [exps env]
  (if (empty? exps)
    true
    (let [value (tiny-eval (first exps) env)]
      (if (and value (seq (rest exps)))
        (recur (rest exps) env)
        value))))

(defn- tiny-apply [proc args env]
  (case (:type proc)
    :primitive (apply (:fn proc) args)
    :compound (eval-sequence (:body proc) (extend-env env (:params proc) args))
    (throw (ex-info (str "Not a procedure: " (pr-str proc)) {:proc proc}))))

(defn- desugar-let [exp]
  (let [bindings (second exp)
        body (drop 2 exp)
        names (map first bindings)
        vals (map second bindings)]
    (cons (list* 'lambda (apply list names) body) vals)))

(defn- desugar-let* [exp]
  (let [bindings (second exp)
        body (drop 2 exp)]
    (cond
      (empty? bindings) (cons 'begin body)
      (empty? (rest bindings)) (list* 'let (list (first bindings)) body)
      :else (list 'let (list (first bindings))
                  (list* 'let* (apply list (rest bindings)) body)))))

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
        (= tag 'define) (let [target (second exp)]
                          (if (symbol? target)
                            (define-var! env (name target) (tiny-eval (nth exp 2) env))
                            (let [fname (name (first target))
                                  params (mapv name (rest target))
                                  body-exps (vec (drop 2 exp))]
                              (define-var! env fname
                                {:type :compound :params params :body body-exps}))))
        (= tag 'lambda) {:type :compound
                         :params (mapv name (second exp))
                         :body (vec (drop 2 exp))}
        (= tag 'begin) (eval-sequence (rest exp) env)
        (= tag 'and) (eval-and (rest exp) env)
        (= tag 'let) (tiny-eval (desugar-let exp) env)
        (= tag 'let*) (tiny-eval (desugar-let* exp) env)
        :else
        (let [proc (tiny-eval tag env)
              args (mapv #(tiny-eval % env) (rest exp))]
          (tiny-apply proc args env))))
    :else (throw (ex-info (str "Unknown expression: " (pr-str exp)) {:exp exp}))))
