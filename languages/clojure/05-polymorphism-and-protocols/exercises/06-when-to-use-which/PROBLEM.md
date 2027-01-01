# Exercise 06: When to Use Which

## What you're learning

You have two ways to choose behavior now. Here a requirement arrives that one of them can't meet.

## The problem

The starter renders texts and links as HTML twice: with a multimethod, and with a protocol. Both work.

Now the same items are also needed as plain text, so `render` gets a second argument. And other teams
will add formats of their own, from their own files, without touching yours.

Pick the version that can grow that way, turn it into `render`, and delete the other one. When the tests
pass, write two sentences in a comment: when would you have picked the other one?

## The interface

```clojure
(render {:type :text :content "Hi"} :html)
;=> "<p>Hi</p>"
(render {:type :link :url "x.org" :label "X"} :html)
;=> "<a href=\"x.org\">X</a>"

(render {:type :text :content "Hi"} :plain)
;=> "Hi"
(render {:type :link :url "x.org" :label "X"} :plain)
;=> "X (x.org)"

;; This is how another team adds a format. The test does it too:
(defmethod render [:text :shout] [item _] ...)
```

## Run the tests

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-06-when-to-use-which-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/polymorphism_and_protocols/ex_06_when_to_use_which.clj`.
