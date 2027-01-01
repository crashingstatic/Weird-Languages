(ns clojure-course.recursion-and-recur.ex-05-my-length)

(defn my-length [xs]
  (loop [remaining xs
         n         0]
    (if (empty? remaining)
      n
      (recur (rest remaining) (inc n)))))

;; A loop needs a name for everything it has to remember: the element before, the run
;; we're in, and the best run so far. Updating best at every step, and not only when a
;; run ends, means that the last run needs no special case.
(defn longest-run [xs]
  (loop [remaining xs
         previous  nil
         run       0
         best      0]
    (if (empty? remaining)
      best
      (let [x   (first remaining)
            run (if (= x previous) (inc run) 1)]
        (recur (rest remaining) x run (max best run))))))
