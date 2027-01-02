(ns clojure-course.functional-foundations.ex-06-power-recursive)

;; One step for every multiplication, and each call waits for the next one, so this takes
;; n steps and n stack frames. Exercise 08 needs far fewer.
;; Ratios keep the negative powers exact.
(defn power [b n]
  (cond
    (zero? n) 1
    (neg? n)  (/ 1 (power b (- n)))
    :else     (* b (power b (dec n)))))
