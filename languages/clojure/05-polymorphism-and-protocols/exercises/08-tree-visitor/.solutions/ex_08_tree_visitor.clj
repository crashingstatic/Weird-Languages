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

;; ---- My part. ----

;; A new operation on old types, and a new type for old operations. Neither needed a change to the
;; library. In Java, one of the two always does.

(defprotocol Visitable
  (visit [this]))

(defn- visit-both [op op-name left right]
  (let [l (visit left)
        r (visit right)]
    {:result (op (:result l) (:result r))
     :ops    (-> (:ops l) (into (:ops r)) (conj op-name))}))

(extend-protocol Visitable
  Num (visit [this] {:result (:value this) :ops []})
  Add (visit [this] (visit-both + "add" (:left this) (:right this)))
  Mul (visit [this] (visit-both * "mul" (:left this) (:right this))))

(defrecord Neg [inner]
  Expr
  (evaluate [this] (- (evaluate inner)))

  Visitable
  (visit [this]
    (let [{:keys [result ops]} (visit inner)]
      {:result (- result) :ops (conj ops "neg")})))
