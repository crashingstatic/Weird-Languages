(ns clojure-course.state-identity-concurrency.ex-03-agent-logger)

(defn make-logger []
  (agent []))

(defn log-message [logger message]
  (send logger conj message))

;; `@logger` never waits. It gives whatever the agent holds right now, and some messages may still be
;; in the queue. That's the price of a `send` that returns at once. `await` puts one more action at
;; the end of the queue, and returns when the agent gets there.
(defn get-logs [logger]
  (await logger)
  @logger)
