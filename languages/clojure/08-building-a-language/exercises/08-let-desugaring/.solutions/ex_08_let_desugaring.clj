(ns clojure-course.building-a-language.ex-08-let-desugaring
  (:require [clojure.pprint :as pprint]))

;; === PROVIDED: environment ===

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
                "not" {:type :primitive :fn not}})))

;; === PROVIDED: eval/apply ===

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

(defn tiny-apply [proc args]
  (case (:type proc)
    :primitive (apply (:fn proc) args)
    :compound (eval-sequence (:body proc) (extend-env (:env proc) (:params proc) args))
    (throw (ex-info (str "Not a procedure: " (pr-str proc)) {:proc proc}))))

;; ((lambda (x y) (+ x y)) 1 2). The values are arguments of the call, so they're evaluated outside, where
;; the new names don't exist yet.
(defn desugar-let [[_ bindings & body]]
  `((~'lambda ~(map first bindings) ~@body) ~@(map second bindings)))

;; One step at a time: a `let` for the first binding, and around the body a `let*` with the rest.
;; `tiny-eval` comes back for that one later.
(defn desugar-let* [[_ bindings & body]]
  (if (empty? bindings)
    `(~'begin ~@body)
    (let [[b & more] bindings]
      `(~'let (~b) (~'let* ~more ~@body)))))

;; === PROVIDED: eval dispatch (with let/let* wired to your functions) ===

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
