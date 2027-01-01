(ns clojure-course.state-identity-concurrency.ex-08-thread-safe-queue)

;; Two queues in one atom: the items, and the callers who wait for one. Each waiting caller is a
;; promise. At least one of the two queues is always empty.
;;
;; Both functions make their decision inside the update. So "there's no item" and "I'm in the line"
;; become true at the same moment. If they were two steps, an item could arrive in between, and nobody
;; would wake the caller up.

(def ^:private nothing clojure.lang.PersistentQueue/EMPTY)

(defn make-queue []
  (atom {:items nothing, :waiting nothing}))

(defn enqueue [q item]
  (let [[before _after] (swap-vals! q (fn [{:keys [waiting] :as state}]
                                        (if (seq waiting)
                                          (update state :waiting pop)
                                          (update state :items conj item))))]
    ;; `deliver` has an effect, so it can't be in the function above, which may run twice.
    (when-let [caller (peek (:waiting before))]
      (deliver caller item))
    nil))

(defn dequeue [q]
  (let [mine (promise)
        [before _after] (swap-vals! q (fn [{:keys [items] :as state}]
                                        (if (seq items)
                                          (update state :items pop)
                                          (update state :waiting conj mine))))]
    (if (seq (:items before))
      (peek (:items before))
      @mine)))

(defn queue-size [q]
  (count (:items @q)))
