(ns clojure-course.macros-and-code-as-data.ex-04-when-not-from-scratch)

;; Everything that can be a function is one. You can test it, pass it around, and change it without
;; compiling its callers again.
(defn when-not-fn [condition f]
  (if condition nil (f)))

;; `(fn [] ...)` is the one thing that a function can't do for its caller. Many macros in real code are
;; this thin: `delay`, `future` and `dosync` wrap their body in a function too.
(defmacro my-when-not [condition & body]
  `(when-not-fn ~condition (fn [] ~@body)))
