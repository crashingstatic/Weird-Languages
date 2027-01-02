(ns clojure-course.data-and-abstraction.ex-03-destructure-args)

(declare x1 y1 x2 y2) ;; lets the file load before you're done — do not modify this line

;; The bodies are finished. Replace each ___ with a destructuring form, so that the
;; names in the body get their values.

;; TASK: The argument is a map like {:first "Ada" :last "Lovelace"}.
(defn full-name [___]
  (str first " " last))

;; TASK: The argument is a map like {:from [0 0] :to [2 4]}.
(defn midpoint [___]
  [(/ (+ x1 x2) 2.0)
   (/ (+ y1 y2) 2.0)])
