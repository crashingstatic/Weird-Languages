(ns clojure-course.polymorphism-and-protocols.ex-06-when-to-use-which)

;; Two things decide here: what the item is, and what it should become. A dispatch function may look at
;; both. Each combination is one method, and everybody can add a row or a column.
(defmulti render
  (fn [item format] [(:type item) format]))

(defmethod render [:text :html] [{:keys [content]} _]
  (str "<p>" content "</p>"))

(defmethod render [:link :html] [{:keys [url label]} _]
  (str "<a href=\"" url "\">" label "</a>"))

(defmethod render [:text :plain] [{:keys [content]} _]
  content)

(defmethod render [:link :plain] [{:keys [url label]} _]
  (str label " (" url ")"))

;; When would I pick the protocol? When the type of the first argument is all that matters, and when
;; several functions belong together, like `area` and `perimeter`.
;;
;; A protocol never looks at the second argument. With one, `format` would end in a `case` inside each
;; method, and another team would have to edit it. It's faster than a multimethod, which counts in code
;; that runs millions of times. Both let types join that somebody else wrote.
