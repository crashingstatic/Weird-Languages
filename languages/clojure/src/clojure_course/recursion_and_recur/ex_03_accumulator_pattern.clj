(ns clojure-course.recursion-and-recur.ex-03-accumulator-pattern)

(def ^:private ___ nil) ;; placeholder — do not modify this line

;; TASK: Turn a list of digits into the number that they spell.
(defn digits->number [digits]
  (loop [remaining digits
         acc       ___]
    (if (empty? remaining)
      acc
      (recur ___ ___))))   ;; the next remaining, the next acc
