(ns datalog.m6-rules-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [datalog.test-timeout :refer [timeout-after]]
            [datalog.facts :as facts]
            [datalog.rules :as r]))

(use-fixtures :each (timeout-after 10000))

(defn family-fb []
  (facts/fact-base
   [[:alice :parent :bob]
    [:bob   :parent :carol]
    [:carol :parent :dave]]))

(def grandparent-rules
  '[[(grandparent ?g ?c)
     [?g :parent ?p]
     [?p :parent ?c]]])

(deftest non-recursive-rule
  (is (= #{[:alice :carol] [:bob :dave]}
         (r/query (family-fb) grandparent-rules
                  '{:find  [?g ?c]
                    :where [(grandparent ?g ?c)]}))))

(deftest rule-with-fixed-arg
  (is (= #{[:alice]}
         (r/query (family-fb) grandparent-rules
                  '{:find  [?g]
                    :where [(grandparent ?g :carol)]}))))

(deftest rule-variables-are-its-own
  (testing "the query's ?p has nothing to do with the ?p inside the rule"
    (is (= #{[:alice :carol] [:bob :dave]}
           (r/query (family-fb) grandparent-rules
                    '{:find  [?p ?x]
                      :where [(grandparent ?p ?x)]}))))
  (testing "nor does a ?p that another clause of the query uses"
    (is (= #{[:alice :bob :carol]}
           (r/query (family-fb) grandparent-rules
                    '{:find  [?a ?p ?x]
                      :where [(grandparent ?a ?x)
                              (grandparent ?p :dave)
                              [?a :parent ?p]]})))))

(deftest rule-that-uses-a-rule
  (is (= #{[:alice :dave]}
         (r/query (family-fb)
                  (conj grandparent-rules
                        '[(great-grandparent ?p ?g)
                          [?p :parent ?c]
                          (grandparent ?c ?g)])
                  '{:find  [?p ?g]
                    :where [(great-grandparent ?p ?g)]}))))

(def role-rules
  '[[(role ?p :parent) [?p :parent ?c]]
    [(role :dave :child)]])

(deftest constant-in-rule-head
  (testing "constants in the head are part of the derived tuple"
    (is (= #{[:alice :parent] [:bob :parent] [:carol :parent] [:dave :child]}
           (r/query (family-fb) role-rules
                    '{:find  [?p ?r]
                      :where [(role ?p ?r)]}))))
  (testing "and can be matched by the query"
    (is (= #{[:dave]}
           (r/query (family-fb) role-rules
                    '{:find  [?p]
                      :where [(role ?p :child)]})))))

(deftest rule-joined-with-data-clause
  (let [fb (facts/add-facts (family-fb)
                            [[:alice :name "Alice"]
                             [:bob   :name "Bob"]])]
    (is (= #{["Alice"]}
           (r/query fb grandparent-rules
                    '{:find  [?n]
                      :where [(grandparent ?g :carol)
                              [?g :name ?n]]})))))

(deftest no-rules-runs-data-only-query
  (is (= #{[:alice] [:bob] [:carol]}
         (r/query (family-fb) []
                  '{:find  [?p]
                    :where [[?p :parent ?c]]}))))

(deftest empty-facts-empty-result
  (is (= #{}
         (r/query (facts/fact-base) grandparent-rules
                  '{:find  [?g ?c]
                    :where [(grandparent ?g ?c)]}))))

(deftest unknown-rule-returns-empty
  (is (= #{}
         (r/query (family-fb) []
                  '{:find  [?x]
                    :where [(unknown-relation ?x)]}))))
