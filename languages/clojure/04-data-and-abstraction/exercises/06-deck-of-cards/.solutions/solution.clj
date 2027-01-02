(ns clojure-course.data-and-abstraction.ex-06-deck-of-cards)

;; A card is just a map. A deck is just a vector of maps.
;; No classes needed — the shape of the data is the API.
(defn make-deck []
  (vec (for [suit [:hearts :diamonds :clubs :spades]
             rank (range 1 14)]
         {:suit suit :rank rank})))

(defn deal [deck n]
  [(vec (take n deck)) (vec (drop n deck))])

(defn cards-of-suit [deck suit]
  (filterv #(= suit (:suit %)) deck))

;; Two maps with the same content are equal, and have the same hash. So a card can be in
;; a set right away, without equals or hashCode. And a set is a function that says
;; whether something is in it, so `remove` can use it as it is.
(defn missing-cards [cards]
  (set (remove (set cards) (make-deck))))
