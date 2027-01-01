(ns clojure-course.macros-and-code-as-data.ex-08-log-context)

;; TASK: Define the dynamic var *log-context*. At first it's {}.

;; The current context.
(defn get-context []
  (throw (ex-info "not implemented" {})))

;; Adds a map to the context while the body runs.
(defmacro with-log-context [context & body]
  `(do ~@body))
