(ns clojure-course.data-and-abstraction.ex-02-assoc-update)

;; assoc and update both return new maps — the original is untouched.
;; This is the basic vocabulary for "modifying" immutable data.
(defn set-name [person new-name]
  (assoc person :name new-name))

(defn birthday [person]
  (update person :age inc))

;; m itself never changes, so (get m from) still works after the dissoc. Taking the key
;; out first also makes (move-key m :a :a) right. contains? asks for the key, so a key
;; whose value is nil moves too.
(defn move-key [m from to]
  (if (contains? m from)
    (assoc (dissoc m from) to (get m from))
    m))
