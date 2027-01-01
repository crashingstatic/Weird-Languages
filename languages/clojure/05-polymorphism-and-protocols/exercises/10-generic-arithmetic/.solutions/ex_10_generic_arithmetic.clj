(ns clojure-course.polymorphism-and-protocols.ex-10-generic-arithmetic
  (:refer-clojure :exclude [zero?]))

(defn make-integer [n]
  {:type :integer :value n})

(defn- gcd [a b]
  (if (clojure.core/zero? b) a (recur b (mod a b))))

;; Dividing by a negative number moves the sign to the numerator.
(defn make-rational [n d]
  (let [g (* (gcd (abs n) (abs d)) (if (neg? d) -1 1))]
    {:type :rational :value [(/ n g) (/ d g)]}))

(defn make-real [x]
  {:type :real :value (double x)})

(defn type-of [x] (:type x))
(defn value-of [x] (:value x))

(def ^:private type-tower [:integer :rational :real])

(defn- height [x]
  (.indexOf type-tower (type-of x)))

;; One method for each step of the tower.
(defmulti ^:private raise type-of)

(defmethod raise :integer [x]
  (make-rational (value-of x) 1))

(defmethod raise :rational [x]
  (let [[n d] (value-of x)]
    (make-real (/ (double n) d))))

;; This is the only place that knows about mixed types. Everything below works on two values of the same
;; type, so a new type needs one step here, and not a method for each of its partners.
(defn- same-type [a b]
  (cond
    (< (height a) (height b)) (recur (raise a) b)
    (> (height a) (height b)) (recur a (raise b))
    :else                     [a b]))

(defmulti ^:private add-same (fn [a _] (type-of a)))

(defmethod add-same :integer [a b]
  (make-integer (+ (value-of a) (value-of b))))

(defmethod add-same :rational [a b]
  (let [[an ad] (value-of a)
        [bn bd] (value-of b)]
    (make-rational (+ (* an bd) (* bn ad)) (* ad bd))))

(defmethod add-same :real [a b]
  (make-real (+ (value-of a) (value-of b))))

(defmulti ^:private mul-same (fn [a _] (type-of a)))

(defmethod mul-same :integer [a b]
  (make-integer (* (value-of a) (value-of b))))

(defmethod mul-same :rational [a b]
  (let [[an ad] (value-of a)
        [bn bd] (value-of b)]
    (make-rational (* an bn) (* ad bd))))

(defmethod mul-same :real [a b]
  (make-real (* (value-of a) (value-of b))))

(defn add [a b]
  (let [[a' b'] (same-type a b)]
    (add-same a' b')))

(defn mul [a b]
  (let [[a' b'] (same-type a b)]
    (mul-same a' b')))

(defn equ? [a b]
  (let [[a' b'] (same-type a b)]
    (= (value-of a') (value-of b'))))

(defn zero? [a]
  (case (type-of a)
    :integer (clojure.core/zero? (value-of a))
    :rational (clojure.core/zero? (first (value-of a)))
    :real (clojure.core/zero? (value-of a))))
