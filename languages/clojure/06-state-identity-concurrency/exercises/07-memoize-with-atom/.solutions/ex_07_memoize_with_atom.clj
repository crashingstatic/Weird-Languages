(ns clojure-course.state-identity-concurrency.ex-07-memoize-with-atom)

;; The cache doesn't hold answers. It holds delays: work that hasn't been done yet, and that is done
;; only once. Making a delay costs nothing, so it doesn't matter that twenty threads each make one, or
;; that `swap!` runs its function again. Only the first delay stays in the map, and everybody opens
;; that one. The first thread to open it does the work, and the others wait for it.
(defn memoize-with-atom [f]
  (let [cache (atom {})]
    (fn [& args]
      (let [mine    (delay (apply f args))
            answers (swap! cache #(if (contains? % args) % (assoc % args mine)))]
        @(get answers args)))))
