(ns clojure-course.building-a-language.ex-09-closures-and-lexical-scope
  (:require [clojure.pprint :as pprint]))

;; The mistake: a body ran in the environment of the *caller*. That's called dynamic scope. Here it runs in
;; the environment where the procedure was made, which is lexical scope. So a procedure has to keep it (two
;; places), and `tiny-apply` doesn't need the caller's any more.
;;
;; Lisp itself had this bug for years, under the name "the funarg problem". Scheme was the first Lisp with
;; lexical scope, in 1975. In Clojure, a var with `^:dynamic` works the old way. That was right for the log
;; context of exercise 07/08, because there, what the caller had set up was the whole point.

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

(defn- tiny-apply [proc args]
  (case (:type proc)
    :primitive (apply (:fn proc) args)
    :compound (eval-sequence (:body proc) (extend-env (:env proc) (:params proc) args))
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
                                {:type :compound :params params :body body-exps :env env}))))
        (= tag 'lambda) {:type :compound
                         :params (mapv name (second exp))
                         :body (vec (drop 2 exp))
                         :env env}
        (= tag 'begin) (eval-sequence (rest exp) env)
        (= tag 'and) (eval-and (rest exp) env)
        (= tag 'let) (tiny-eval (desugar-let exp) env)
        (= tag 'let*) (tiny-eval (desugar-let* exp) env)
        :else
        (let [proc (tiny-eval tag env)
              args (mapv #(tiny-eval % env) (rest exp))]
          (tiny-apply proc args))))
    :else (throw (ex-info (str "Unknown expression: " (pr-str exp)) {:exp exp}))))
