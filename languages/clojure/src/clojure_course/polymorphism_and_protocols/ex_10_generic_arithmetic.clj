(ns clojure-course.polymorphism-and-protocols.ex-10-generic-arithmetic
  (:refer-clojure :exclude [zero?]))

;; SICP 2.5.2: arithmetic over :integer, :rational and :real.
;;
;; Your `zero?` replaces Clojure's in this file. To test a plain number, call
;; `clojure.core/zero?`. A bare `zero?` inside your own calls itself forever.

(defn make-integer [n]
  (throw (ex-info "not implemented" {})))

(defn make-rational [n d]
  (throw (ex-info "not implemented" {})))

(defn make-real [x]
  (throw (ex-info "not implemented" {})))

(defn type-of [x]
  (throw (ex-info "not implemented" {})))

(defn value-of [x]
  (throw (ex-info "not implemented" {})))

(defn add [a b]
  (throw (ex-info "not implemented" {})))

(defn mul [a b]
  (throw (ex-info "not implemented" {})))

(defn equ? [a b]
  (throw (ex-info "not implemented" {})))

(defn zero? [a]
  (throw (ex-info "not implemented" {})))
