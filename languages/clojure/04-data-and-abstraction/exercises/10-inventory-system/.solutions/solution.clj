(ns clojure-course.data-and-abstraction.ex-10-inventory-system)

;; Representation: a map from item keyword to
;; {:price p :qty q :supplier s}.
;; The map is the inventory. Empty inventory is an empty map.
(def empty-inventory {})

(defn add-stock [inv item price qty supplier]
  (if (contains? inv item)
    (update-in inv [item :qty] + qty)
    (assoc inv item {:price price :qty qty :supplier supplier})))

(defn sell-item [inv item]
  (if (pos? (get-in inv [item :qty] 0))
    (update-in inv [item :qty] dec)
    inv))

(defn low-stock-items [inv threshold]
  (set (for [[item {:keys [qty]}] inv
             :when (<= qty threshold)]
         item)))

;; The inventory is organized by item, and this question is asked by supplier. Turning a
;; map around like this is a fold again, as in 02/08.
(defn suppliers-to-call [inv threshold]
  (reduce (fn [calls item]
            (update calls (get-in inv [item :supplier]) (fnil conj #{}) item))
          {}
          (low-stock-items inv threshold)))

(defn total-value [inv]
  (reduce + 0 (for [{:keys [price qty]} (vals inv)]
                (* price qty))))
