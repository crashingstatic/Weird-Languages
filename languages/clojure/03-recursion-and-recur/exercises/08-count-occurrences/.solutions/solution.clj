(ns clojure-course.recursion-and-recur.ex-08-count-occurrences)

;; todo is what the call stack would have remembered: everything we've seen and haven't
;; looked into yet. It's an ordinary list now, so its size is limited by memory and not by
;; the stack. A branch puts its children on the list, and a leaf is counted or not.
;;
;; So recur can do a tree after all, if you keep the stack yourself. Most of the time
;; exercise 07's version is the better one, because real data is rarely this deep.
(defn count-occurrences [target coll]
  (loop [todo (list coll)
         n    0]
    (if (empty? todo)
      n
      (let [x    (first todo)
            more (rest todo)]
        (cond
          (sequential? x) (recur (into more x) n)
          (= target x)    (recur more (inc n))
          :else           (recur more n))))))
