(ns clojure-course.building-a-language.ex-03-env-lookup)

(def ^:private ___ nil)

;; An environment is a list of frames.
;; Each frame is an atom containing a map of {name-string -> value}.
;;
;; Example:
;;   (list (atom {"x" 10, "y" 20})
;;         (atom {"z" 30}))
;;
;; The first frame is the innermost (most recent) scope.

;; TASK: Fill in each ___. A name can be bound more than once. The innermost one counts.

(defn lookup-var [env var-name]
  (cond
    (empty? env)
    (throw (ex-info (str "Unbound variable: " var-name) {:var var-name}))

    ___
    ___

    :else
    ___))
