(ns datalog.syntax
  "Milestone 8 — Surface syntax macros.

   Two thin macros that let the user write rules and queries without
   quoting everything. The lesson from aspect 07 governs the design:
   the macros do *no* work beyond rearranging syntax. All the logic
   lives in `datalog.rules`. If you find yourself doing real work in
   a macro body, it should be a function instead.

   Keep `*rules*` as the registry your `defrule` updates. When does a
   macro run, and when does a rule get registered? If `?-` never finds
   any rules, that's why."
  (:require [datalog.rules :as r]))

(def ^:dynamic *rules*
  "A registry of currently-defined rules. `defrule` conjoins to it,
   `?-` reads from it."
  (atom []))

(defn reset-rules!
  "Clear the rule registry."
  []
  (reset! *rules* []))

(defmacro defrule
  "Add a rule to the global registry, without quoting.

       (defrule (ancestor ?a ?d) [?a :parent ?d])

   adds the rule `[(ancestor ?a ?d) [?a :parent ?d]]` to *rules*."
  [_head & _body]
  `(throw (ex-info "not implemented" {:milestone 8})))

(defmacro ?-
  "Run a query without quoting, with the rules in *rules*.

       (?- facts [?a] (ancestor ?a :dave))

   asks for every ?a that is an ancestor of :dave."
  [_facts _find-vec & _where-clauses]
  `(throw (ex-info "not implemented" {:milestone 8})))
