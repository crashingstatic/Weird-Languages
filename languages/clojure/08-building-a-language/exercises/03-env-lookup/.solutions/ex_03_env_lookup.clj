(ns clojure-course.building-a-language.ex-03-env-lookup)

;; An environment is a list of frames.
;; Each frame is an atom containing a map of {name-string -> value}.
;;
;; Example:
;;   (list (atom {"x" 10, "y" 20})
;;         (atom {"z" 30}))
;;
;; The first frame is the innermost (most recent) scope.

(defn lookup-var [env var-name]
  (cond
    (empty? env)
    (throw (ex-info (str "Unbound variable: " var-name) {:var var-name}))

    ;; `contains?` asks whether the name is there. Asking for its value isn't the same question, because
    ;; a variable may be false or nil.
    (contains? @(first env) var-name)
    (get @(first env) var-name)

    :else
    (recur (rest env) var-name)))
