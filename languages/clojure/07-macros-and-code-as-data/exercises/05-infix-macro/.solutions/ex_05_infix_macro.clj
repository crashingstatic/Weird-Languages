(ns clojure-course.macros-and-code-as-data.ex-05-infix-macro)

;; The operators, from those that are applied last to those that are applied first.
(def ^:private levels
  '[#{= < > <= >=} #{+ -} #{* /}])

(defn- last-position
  "Where the last of these operators stands in the form, or nil. Operators stand at odd positions."
  [operators form]
  (last (filter #(contains? operators (nth form %))
                (range 1 (count form) 2))))

;; The operator that's applied last is the root of the tree. So find that one, and do the same with
;; both sides. In `10 - 3 - 2` it's the second minus, and that's what "from left to right" means.
;;
;; This is a function from a list to a list. It can be tried in the REPL, without any macro:
;; (infix->prefix '(1 + 2 * 3)) is (+ 1 (* 2 3)).
(defn infix->prefix [form]
  (if (= 1 (count form))
    (first form)
    (let [root (some #(last-position % form) levels)]
      (when-not root
        (throw (ex-info (str "No operator in " (pr-str form)) {:form form})))
      (list (nth form root)
            (infix->prefix (take root form))
            (infix->prefix (drop (inc root) form))))))

(defmacro infix [& form]
  (infix->prefix form))
