(ns clojure-course.data-and-abstraction.ex-07-nested-update)

;; A change three levels down needs a new map on each of the three levels. But only on
;; the way there: every other branch is the same object as before.
;;
;; A missing key needs no extra case. update gives nil to its function, and update on nil
;; makes a map.
(defn my-update-in [m [k & more] f]
  (if more
    (update m k my-update-in more f)
    (update m k f)))

;; With Clojure's own version, you could also write (update-in data [team player stat]
;; (fnil inc 0)).
(defn inc-stat [data team player stat]
  (my-update-in data [team player stat] (fnil inc 0)))

(defn add-player [data team player]
  (my-update-in data [team player] #(or % {:goals 0 :assists 0})))
