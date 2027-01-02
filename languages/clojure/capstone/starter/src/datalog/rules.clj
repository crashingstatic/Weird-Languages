(ns datalog.rules
  "Milestones 6 & 7 — Rules and recursive rules.

   A rule is a vector `[head & body]` where `head` is a list shaped
   like `(rel-name ?arg1 ?arg2 ...)` and `body` is a sequence of
   clauses. Head arguments can also be constants, and the body can be
   empty:

     [(role ?p :parent) [?p :parent ?c]]   ; derives e.g. [:alice :parent]
     [(role :dave :child)]                 ; always derives [:dave :child]

   Clauses are either patterns (vectors) or uses of a rule (lists). If
   several rules have the same name, each of them gives answers. If none
   has it, there are no answers.

   A rule's variables are its own: a query may use the same names for
   something else.

   In M7, a rule may use itself, directly or through another rule, and
   the facts may form a circle. `query` still has to end."
  (:require [datalog.unify :as u]
            [datalog.query :as q]))

(defn query
  "Like `datalog.query/query`, but the :where clauses may use rules.
   `rules` is a sequence of them."
  [_fb _rules _query-map]
  (throw (ex-info "not implemented" {:milestone 6})))
