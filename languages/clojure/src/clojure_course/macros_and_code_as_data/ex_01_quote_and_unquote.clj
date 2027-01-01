(ns clojure-course.macros-and-code-as-data.ex-01-quote-and-unquote)

;; TASK: Fill in each ___. All four give back code as data.

(def ^:private ___ nil)

;; The symbol hello, and not a string.
(defn quoted-symbol []
  ___)

;; The code that adds 1 to x.
(defn make-inc-form [x]
  ___)

;; The code that adds up all the args.
(defn make-sum-form [args]
  ___)

;; A `let` that binds the symbol to the value, around the body.
(defn make-let-form [sym value body]
  ___)
