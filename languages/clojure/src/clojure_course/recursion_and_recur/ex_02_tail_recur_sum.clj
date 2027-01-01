(ns clojure-course.recursion-and-recur.ex-02-tail-recur-sum)

;; This version works, until xs is too long for the stack.
;; (defn alternating-sum [xs]
;;   (if (empty? xs)
;;     0
;;     (- (first xs) (alternating-sum (rest xs)))))

(def ^:private ___ nil) ;; placeholder — do not modify this line

;; TASK: The same function with loop/recur. Fill in the four blanks.
(defn alternating-sum [xs]
  (loop [remaining xs
         sign      ___
         acc       0]
    (if (empty? remaining)
      acc
      (recur ___ ___ ___))))   ;; the next remaining, sign and acc
