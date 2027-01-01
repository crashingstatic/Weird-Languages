(ns clojure-course.polymorphism-and-protocols.ex-06-when-to-use-which)

;; Version 1: a multimethod. The items are plain maps, such as {:type :text :content "Hi"}.

(defmulti render-multi :type)

(defmethod render-multi :text [{:keys [content]}]
  (str "<p>" content "</p>"))

(defmethod render-multi :link [{:keys [url label]}]
  (str "<a href=\"" url "\">" label "</a>"))

;; Version 2: a protocol. The items are records, such as (->Text "Hi").

(defprotocol Renderable
  (render-protocol [this]))

(defrecord Text [content]
  Renderable
  (render-protocol [this] (str "<p>" content "</p>")))

(defrecord Link [url label]
  Renderable
  (render-protocol [this] (str "<a href=\"" url "\">" label "</a>")))

;; TASK: Turn one of them into `render`, which takes an item and a format, and delete the other one.

(defn render [item format]
  (throw (ex-info "not implemented" {})))
