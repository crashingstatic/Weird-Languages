(ns clojure-course.polymorphism-and-protocols.ex-09-tagged-arithmetic)

(defn attach-tag [tag datum]
  {:tag tag :datum datum})

(defn type-tag [tagged]
  (:tag tagged))

(defn contents [tagged]
  (:datum tagged))

;; The table is a map from [operation tags] to a function. `defmulti` keeps one like it, with one
;; difference: there's one table for everybody, and `defmethod` changes it. Here `install` gives back a
;; new table, so two parts of a program can disagree about what `:add` can do.
(defn install [table op tags f]
  (assoc table [op tags] f))

(defn apply-generic [table op & args]
  (let [tags (mapv type-tag args)
        f    (get table [op tags])]
    (if f
      (apply f (map contents args))
      (throw (ex-info (str "No implementation of " op " for " tags) {:op op :tags tags})))))

(defn- add-rationals [[an ad] [bn bd]]
  (attach-tag :rational [(+ (* an bd) (* bn ad)) (* ad bd)]))

(def arithmetic
  (-> {}
      (install :add [:integer :integer]   (fn [a b] (attach-tag :integer (+ a b))))
      (install :add [:rational :rational] add-rationals)
      (install :add [:integer :rational]  (fn [a b] (add-rationals [a 1] b)))
      (install :add [:rational :integer]  (fn [a b] (add-rationals a [b 1])))))
