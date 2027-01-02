(ns clojure-course.polymorphism-and-protocols.ex-09-tagged-arithmetic-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.polymorphism-and-protocols.ex-09-tagged-arithmetic :as sut]))

(use-fixtures :each (timeout-after 10000))

(defn- integer [n] (sut/attach-tag :integer n))
(defn- rational [n d] (sut/attach-tag :rational [n d]))

(defn- tag-and-contents [tagged]
  [(sut/type-tag tagged) (sut/contents tagged)])

(deftest attach-tag-test
  (testing "what was put together can be taken apart"
    (is (= [:integer 42] (tag-and-contents (integer 42))))
    (is (= [:rational [1 2]] (tag-and-contents (rational 1 2))))
    (is (= [:flag false] (tag-and-contents (sut/attach-tag :flag false))))))

(deftest install-test
  (testing "the implementation gets the contents, and its result comes back as it is"
    (let [table (sut/install {} :join [:word :word] str)]
      (is (= "ab" (sut/apply-generic table :join
                                     (sut/attach-tag :word "a") (sut/attach-tag :word "b"))))))
  (testing "the order of the tags counts"
    (let [table (-> {}
                    (sut/install :join [:word :integer] (fn [_ _] :word-first))
                    (sut/install :join [:integer :word] (fn [_ _] :integer-first)))]
      (is (= :word-first
             (sut/apply-generic table :join (sut/attach-tag :word "a") (integer 1))))
      (is (= :integer-first
             (sut/apply-generic table :join (integer 1) (sut/attach-tag :word "a")))))))

(deftest arithmetic-test
  (testing "3 + 5 = 8"
    (is (= [:integer 8]
           (tag-and-contents (sut/apply-generic sut/arithmetic :add (integer 3) (integer 5))))))
  (testing "1/2 + 1/3 = 5/6"
    (is (= [:rational [5 6]]
           (tag-and-contents (sut/apply-generic sut/arithmetic :add (rational 1 2) (rational 1 3))))))
  (testing "2 + 1/3 = 7/3"
    (is (= [:rational [7 3]]
           (tag-and-contents (sut/apply-generic sut/arithmetic :add (integer 2) (rational 1 3))))))
  (testing "1/4 + 3 = 13/4"
    (is (= [:rational [13 4]]
           (tag-and-contents (sut/apply-generic sut/arithmetic :add (rational 1 4) (integer 3)))))))

(deftest new-operation-test
  (let [bigger (sut/install sut/arithmetic :negate [:integer] #(sut/attach-tag :integer (- %)))]
    (testing "a new operation, with one argument"
      (is (= [:integer -7] (tag-and-contents (sut/apply-generic bigger :negate (integer 7))))))
    (testing "the bigger table can still add"
      (is (= [:integer 8] (tag-and-contents (sut/apply-generic bigger :add (integer 3) (integer 5))))))
    (testing "the old table hasn't learned anything, and its error names the operation and the tag"
      (is (thrown-with-msg? Exception #"(?s)(:negate.*:integer|:integer.*:negate)"
                            (sut/apply-generic sut/arithmetic :negate (integer 7)))))
    (testing "an operation with the wrong tags is an error, too"
      (is (thrown-with-msg? Exception #"(?s)(:negate.*:rational|:rational.*:negate)"
                            (sut/apply-generic bigger :negate (rational 1 2)))))))
