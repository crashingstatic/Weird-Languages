(ns clojure-course.macros-and-code-as-data.ex-08-log-context)

(def ^:dynamic *log-context* {})

(defn get-context []
  *log-context*)

;; `binding` gives the var another value in this thread, for as long as the body runs. It puts the old one
;; back by itself, however the body ends. So no function in between has to pass the context on, and the
;; macro has nothing to clean up.
;;
;; The last question in PROBLEM.md gives ({} {}). `map` is lazy, so nobody has called `get-context` yet
;; when the body ends. By the time the REPL prints the result, the context is gone. "While the body runs"
;; and "in the body" aren't the same.
(defmacro with-log-context [context & body]
  `(binding [*log-context* (merge *log-context* ~context)]
     ~@body))
