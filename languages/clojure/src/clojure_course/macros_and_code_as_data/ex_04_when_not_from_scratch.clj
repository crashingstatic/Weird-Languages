(ns clojure-course.macros-and-code-as-data.ex-04-when-not-from-scratch)

(defn when-not-fn
  "Calls f, a function without arguments, if the condition is false or nil. Otherwise gives nil."
  [condition f]
  (throw (ex-info "not implemented" {})))

;; Runs the body if the condition is false or nil, and leaves the decision to `when-not-fn`.
(defmacro my-when-not [condition & body]
  nil)
