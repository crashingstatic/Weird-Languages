(ns clojure-course.data-and-abstraction.ex-09-interval-arithmetic)

;; Representation: a two-element vector [lo hi].
(defn make-interval [lo hi] [lo hi])
(defn lower-bound [i] (first i))
(defn upper-bound [i] (second i))

(defn contains-zero? [i]
  (<= (lower-bound i) 0 (upper-bound i)))

(defn width [i]
  (/ (- (upper-bound i) (lower-bound i)) 2.0))

;; [a,b] + [c,d] = [a+c, b+d]
(defn add-interval [a b]
  (make-interval (+ (lower-bound a) (lower-bound b))
                 (+ (upper-bound a) (upper-bound b))))

;; [a,b] * [c,d]: the result spans the min to max of all four products.
;; This handles negative intervals correctly without case analysis.
(defn mul-interval [a b]
  (let [p1 (* (lower-bound a) (lower-bound b))
        p2 (* (lower-bound a) (upper-bound b))
        p3 (* (upper-bound a) (lower-bound b))
        p4 (* (upper-bound a) (upper-bound b))]
    (make-interval (min p1 p2 p3 p4)
                   (max p1 p2 p3 p4))))

;; Dividing is multiplying by 1/b, and 1/x gets smaller when x gets larger, so the ends
;; change places. If b goes from -1 to 2, then 1/b is anything up to -1, or anything from
;; 1/2 up. That's two intervals and not one. Without the check, the answer for 1/b would
;; be [-1, 1/2], which looks fine and is wrong nearly everywhere (SICP, exercise 2.10).
(defn div-interval [a b]
  (when (contains-zero? b)
    (throw (ex-info "Can't divide by an interval that contains zero" {:divisor b})))
  (mul-interval a (make-interval (/ 1 (upper-bound b))
                                 (/ 1 (lower-bound b)))))
