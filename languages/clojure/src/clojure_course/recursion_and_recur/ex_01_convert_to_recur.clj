(ns clojure-course.recursion-and-recur.ex-01-convert-to-recur)

;; This version works, until n is too large for the stack.
;; (defn factorial [n]
;;   (if (<= n 1)
;;     1
;;     (*' n (factorial (dec n)))))

(def ^:private ___ nil) ;; placeholder — do not modify this line

;; TASK: The same function with loop/recur. Fill in the three blanks.
(defn factorial [n]
  (loop [i   n
         acc ___]
    (if (<= i 1)
      acc
      (recur ___ ___))))   ;; the next i, the next acc
