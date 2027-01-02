(ns clojure-course.functional-foundations.ex-01-hello-values)

(def pi 3.14159)

(def greeting "Hello, Clojure!")

(defn circle-area [r]
  (* pi r r))

;; Dividing two whole numbers loses nothing: the answer is a ratio, not 3 or 3.5.
(def value-1 7/2)

;; One question about three numbers: are they in increasing order? C reads 1 < 5 < 3
;; as (1 < 5) < 3, which is true.
(def value-2 false)

;; A function can take any number of arguments, so this is 10 - 3 - 2, times 2.
(def value-3 10)
