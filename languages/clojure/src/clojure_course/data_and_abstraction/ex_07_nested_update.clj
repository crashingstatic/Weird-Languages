(ns clojure-course.data-and-abstraction.ex-07-nested-update)

(defn my-update-in
  "Return m with the value at the end of path replaced by (f value).
   path is a vector of at least one key. Keys that are missing are created."
  [m path f]
  (throw (ex-info "not implemented" {})))

(defn inc-stat
  "Return data with the given stat incremented by 1. What isn't there counts as 0."
  [data team player stat]
  (throw (ex-info "not implemented" {})))

(defn add-player
  "Return data with a new player added to team with {:goals 0 :assists 0}.
   A player who is already there keeps their stats."
  [data team player]
  (throw (ex-info "not implemented" {})))
