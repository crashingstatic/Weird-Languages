(ns clojure-course.recursion-and-recur.ex-04-my-reverse)

;; conj puts a new element at the front of a list. So one walk through xs reverses it.
;; On a vector, conj adds at the end, and the order would stay the same.
(defn my-reverse [xs]
  (loop [remaining xs
         acc       ()]
    (if (empty? remaining)
      acc
      (recur (rest remaining) (conj acc (first remaining))))))
