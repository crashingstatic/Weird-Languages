(ns clojure-course.macros-and-code-as-data.ex-06-with-timing)

;; Runs the body and gives back a map:
;;   :result      the last value of the body
;;   :elapsed-ms  how many milliseconds it took
(defmacro with-timing [& body]
  nil)
