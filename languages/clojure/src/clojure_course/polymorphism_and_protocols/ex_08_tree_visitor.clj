(ns clojure-course.polymorphism-and-protocols.ex-08-tree-visitor)

;; ---- Somebody else's library. Don't change it. ----

(defprotocol Expr
  (evaluate [this]))

(defrecord Num [value]
  Expr
  (evaluate [this] value))

(defrecord Add [left right]
  Expr
  (evaluate [this] (+ (evaluate left) (evaluate right))))

(defrecord Mul [left right]
  Expr
  (evaluate [this] (* (evaluate left) (evaluate right))))

;; ---- Your part. Change everything below. ----

;; 1. A new operation for their types.
(defn visit [expr]
  (throw (ex-info "not implemented" {})))

;; 2. A new type for both operations. It can't do anything yet.
(defrecord Neg [inner])
