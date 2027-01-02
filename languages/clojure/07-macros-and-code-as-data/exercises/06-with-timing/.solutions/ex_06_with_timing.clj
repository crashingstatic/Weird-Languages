(ns clojure-course.macros-and-code-as-data.ex-06-with-timing)

;; `start#` becomes a name that nobody else has, such as `start__1234__auto__`. Every `start#` in the same
;; template is the same name. The body is the caller's code, so it must not see any of them.
;;
;; A plain `start` doesn't even compile here: the backquote would write it with its namespace, and `let`
;; refuses that. Clojure makes you say `~'start` if you want to be unsafe.
(defmacro with-timing [& body]
  `(let [start#  (System/nanoTime)
         result# (do ~@body)
         end#    (System/nanoTime)]
     {:result result# :elapsed-ms (/ (- end# start#) 1e6)}))
