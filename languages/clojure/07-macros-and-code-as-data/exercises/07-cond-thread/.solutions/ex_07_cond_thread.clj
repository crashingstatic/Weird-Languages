(ns clojure-course.macros-and-code-as-data.ex-07-cond-thread)

;; The obvious expansion is `(if test (rest of it, on the new value) (rest of it, on the old one))`. It
;; gives the right answers, and the rest of it is there twice. With 13 steps, the last one is there 4,096
;; times, and the compiler gives up.
;;
;; Here, each step is one line of a `let`, and every line gives the same name a new value. The name comes
;; from `gensym` and not from `value#`, because `steps` is built in a template of its own, and a `value#`
;; means another name there.
(defmacro my-cond-> [value & clauses]
  (let [v     (gensym "value")
        steps (for [[test form] (partition 2 clauses)]
                `(if ~test (-> ~v ~form) ~v))]
    `(let [~v ~value
           ~@(interleave (repeat v) steps)]
       ~v)))
