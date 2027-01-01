# Exercise 08: Tree Visitor

## What you're learning

With classes, a new node type is easy, and a new operation means editing every class. The Visitor
pattern turns that around: each class gets an `accept` method in advance. What does it take here?

## The problem

The top of the starter is somebody else's library: the protocol `Expr` with `evaluate`, and the records
`Num`, `Add` and `Mul`. Leave it as it is. Below it, add

1. a new **operation** for their three types. `visit` gives the result and a log of what was done:
   `"add"` or `"mul"`, left subtree first, then right, then the node itself.
2. a new **type** for both operations. `Neg` has one field, `inner`, and stands for minus `inner`. It
   logs `"neg"`.

## The interface

```clojure
(visit (->Num 5))                              ;=> {:result 5 :ops []}
(visit (->Add (->Num 5) (->Num 3)))            ;=> {:result 8 :ops ["add"]}

(evaluate (->Neg (->Num 3)))                   ;=> -3
(visit (->Mul (->Neg (->Num 2)) (->Num 3)))    ;=> {:result -6 :ops ["neg" "mul"]}
```

## Run the tests

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-08-tree-visitor-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/polymorphism_and_protocols/ex_08_tree_visitor.clj`.
