(ns clojure-course.recursion-and-recur.ex-01-convert-to-recur)

;; In the recursive version, every *' waits for the call inside it, and each one that
;; waits needs a stack frame. Here the multiplication is done before the jump, so
;; nothing waits. acc is the product of the numbers we've passed, and acc times i! is
;; always the answer.
(defn factorial [n]
  (loop [i   n
         acc 1]
    (if (<= i 1)
      acc
      (recur (dec i) (*' acc i)))))
