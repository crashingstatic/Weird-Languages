(ns datalog.query
  "Milestones 3–5. Every answer is a map of bindings. M3 asks one
   pattern, M4 several at once, and M5 picks the variables to show."
  (:require [datalog.facts :as facts]
            [datalog.unify :as u]))

(defn query-clause
  "Milestone 3. Match a single pattern against every fact in the
   fact-base. Returns a sequence of binding maps, one per matching
   fact. The 3-arg form starts with bindings that already hold."
  ([_fb _pattern]
   (throw (ex-info "not implemented" {:milestone 3})))
  ([_fb _bindings _pattern]
   (throw (ex-info "not implemented" {:milestone 3}))))

(defn query-where
  "Milestone 4. All binding maps that satisfy every clause. Clauses that
   share a variable must agree on it. Search for: natural join."
  [_fb _clauses]
  (throw (ex-info "not implemented" {:milestone 4})))

(defn query
  "Milestone 5. Run a query of shape {:find [...] :where [...]} against
   the fact-base. Returns a set of vectors, each with the values of the
   :find variables in that order. Rules come in M6."
  [_fb _query-map]
  (throw (ex-info "not implemented" {:milestone 5})))
