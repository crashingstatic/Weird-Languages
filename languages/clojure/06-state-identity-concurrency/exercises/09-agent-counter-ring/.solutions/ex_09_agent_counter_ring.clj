(ns clojure-course.state-identity-concurrency.ex-09-agent-counter-ring)

(defn make-ring [n counter]
  {:agents  (vec (repeatedly n #(agent 0)))
   :counter counter})

;; The token is nothing but the arguments of the next `send`. Each agent knows only what to do when
;; the token arrives, and nobody has a loop.
(defn- take-token [visits {:keys [agents counter] :as ring} position stops-left done]
  (swap! counter inc)
  (if (= 1 stops-left)
    (deliver done true)
    (let [next-position (mod (inc position) (count agents))]
      (send (agents next-position) take-token ring next-position (dec stops-left) done)))
  (inc visits))

;; Two waits, for two different things. `done` says that the last agent has the token. But it says so
;; from inside that agent's action, and the agent's state only changes when the action returns. `await`
;; is enough for that one, because by now every action has been sent.
(defn start-token [{:keys [agents] :as ring} hops]
  (when (pos? hops)
    (let [done (promise)]
      (send (first agents) take-token ring 0 hops done)
      @done
      (apply await agents)))
  nil)

(defn visits [{:keys [agents]}]
  (mapv deref agents))
