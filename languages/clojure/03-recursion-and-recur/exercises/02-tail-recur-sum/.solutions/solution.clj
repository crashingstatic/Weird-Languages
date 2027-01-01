(ns clojure-course.recursion-and-recur.ex-02-tail-recur-sum)

;; a - (b - (c - d)) is a - b + c - d. The product in exercise 01 came out right because
;; * doesn't care about the order. - does, so the loop has to carry one more thing that
;; the stack used to remember: how many minus signs are still waiting, as one sign.
(defn alternating-sum [xs]
  (loop [remaining xs
         sign      1
         acc       0]
    (if (empty? remaining)
      acc
      (recur (rest remaining)
             (- sign)
             (+ acc (* sign (first remaining)))))))
