(ns clojure-course.state-identity-concurrency.ex-09-agent-counter-ring)

;; A ring of agents that pass a token on.

(defn make-ring
  "A ring of n agents. counter is an atom, and every stop of the token adds 1 to it."
  [n counter]
  (throw (ex-info "not implemented" {})))

(defn start-token
  "Gives the token to the first agent. Returns when it has made that many stops and has come to rest."
  [ring hops]
  (throw (ex-info "not implemented" {})))

(defn visits
  "How often each agent has had the token so far, in order."
  [ring]
  (throw (ex-info "not implemented" {})))
