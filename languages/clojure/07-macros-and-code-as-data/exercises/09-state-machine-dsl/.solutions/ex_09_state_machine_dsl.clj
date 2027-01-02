(ns clojure-course.macros-and-code-as-data.ex-09-state-machine-dsl)

(defn- missing-states
  "The states that a table leads to and has no row for."
  [table]
  (remove #(contains? table %) (mapcat vals (vals table))))

(defn run-machine [table state events]
  (reduce (fn [state event] (get-in table [state event] state))
          state
          events))

;; Running the machine is a job for a function. The check is why there's a macro at all: this part runs
;; while the program is compiled. A function could only complain when somebody calls it.
(defmacro defstate-machine [name table]
  (when-let [[state] (seq (missing-states table))]
    (throw (ex-info (str name " leads to " state ", which has no row in the table.")
                    {:machine name :state state})))
  `(defn ~name [state# events#]
     (run-machine ~table state# events#)))
