(ns clojure-course.functional-foundations.ex-07-gcd-euclid)

;; Euclid's algorithm: the GCD doesn't change when you replace
;; (a, b) with (b, a mod b). The process terminates because the
;; second argument strictly decreases toward zero.
;; `recur` is a call to the function itself that reuses the stack frame. Aspect 03 is
;; about that, and here a plain call to gcd works just as well.
(defn gcd [a b]
  (let [a (Math/abs a)
        b (Math/abs b)]
    (if (zero? b)
      a
      (recur b (mod a b)))))
