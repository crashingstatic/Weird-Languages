(ns clojure-course.functional-foundations.ex-02-let-binding)

;; In C, t would change twice. Here each step is a value of its own, built from
;; t and from the names above it.
(defn hms [t]
  (let [h (quot t 3600)
        m (quot (- t (* h 3600)) 60)
        s (rem t 60)]
    [h m s]))

;; The second x is a new name that hides the first one. Nothing was overwritten, and f
;; still sees the x that was there when it was made. With a variable that changes, as
;; in JavaScript or Python, the answer would be 2.
(def what-f-returns 1)
