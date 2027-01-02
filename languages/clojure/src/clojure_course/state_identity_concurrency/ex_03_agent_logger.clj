(ns clojure-course.state-identity-concurrency.ex-03-agent-logger)

;; TASK: Fill in the ___ in `get-logs`. The other two functions are finished.

(def ^:private ___ nil)

(defn make-logger []
  (agent []))

(defn log-message [logger message]
  (send logger conj message))

;; Every message that this thread logged before it called `get-logs`, oldest first.
(defn get-logs [logger]
  ___)
