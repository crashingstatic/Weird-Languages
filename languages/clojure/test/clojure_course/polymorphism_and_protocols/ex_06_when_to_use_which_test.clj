(ns clojure-course.polymorphism-and-protocols.ex-06-when-to-use-which-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure.string :as str]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.polymorphism-and-protocols.ex-06-when-to-use-which :as sut]))

(use-fixtures :each (timeout-after 10000))

(def ^:private text {:type :text :content "Hello"})
(def ^:private link {:type :link :url "http://example.com" :label "Click here"})

(deftest html-test
  (testing "text becomes a paragraph, and a link becomes an anchor"
    (is (= "<p>Hello</p>" (sut/render text :html)))
    (is (= "<p></p>" (sut/render {:type :text :content ""} :html)))
    (is (= "<a href=\"http://example.com\">Click here</a>" (sut/render link :html)))))

(deftest plain-test
  (testing "the same items without HTML"
    (is (= "Hello" (sut/render text :plain)))
    (is (= "Click here (http://example.com)" (sut/render link :plain)))))

(deftest another-teams-format-test
  (testing "a format that is added from this file"
    (defmethod sut/render [:text :shout] [item _]
      (str (str/upper-case (:content item)) "!"))
    (is (= "HELLO!" (sut/render text :shout)))
    (is (= "<p>Hello</p>" (sut/render text :html)) "the old formats still work"))
  (testing "an item that is added from this file"
    (defmethod sut/render [:line :plain] [_ _] "----")
    (is (= "----" (sut/render {:type :line} :plain)))))
