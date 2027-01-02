(ns clojure-course.macros-and-code-as-data.ex-10-when-not-to-write-a-macro)

;; --- PROVIDED: the macro. Leave it as it is. ---
(defmacro apply-transforms-macro [val transforms]
  `(-> ~val ~@transforms))

;; (a)
(defn apply-transforms [val transforms]
  (reduce (fn [v f] (f v)) val transforms))

;; (b) The macro puts the value into `(partial + 1)` as its second element. That's `(partial 1 + 1)`: no
;; error, and no 2 either, but a function. Others that work are '(0 (repeat 3 inc)) and
;; '(5 [(fn [x] (* x 2))]).
(def failing-args
  '(1 [(partial + 1)]))

;; (c) The macro never sees the functions, only the code that stands in their place, so it works only if
;; the list is written out and each step looks like `->` wants it. It also can't be passed to `map` or
;; `reduce`, because it isn't a value.
