(ns clojure-course.polymorphism-and-protocols.ex-07-expr-eval-multi)

;; Expressions are maps with an :op key:
;;   {:op :number :value 5}
;;   {:op :sum :left expr :right expr}
;;   {:op :product :left expr :right expr}
;;
;; TASK: Turn both functions into multimethods.

(defn eval-expr [expr]
  (throw (ex-info "not implemented" {})))

(defn stringify [expr]
  (throw (ex-info "not implemented" {})))
