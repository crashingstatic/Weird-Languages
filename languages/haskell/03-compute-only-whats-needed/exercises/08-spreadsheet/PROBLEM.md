# Exercise 08: A Spreadsheet

## What you're learning

In a spreadsheet, a formula can read any other cell, wherever it is. So before computing
anything, a spreadsheet program must find an order in which every formula comes after the
cells it reads. That means a dependency graph and a topological sort, plus some way to
record what's already done.

Look at what you did in the last few exercises, and ask how much of that you still need.

## The problem

A formula is a function. It receives a way to read cells, and gives a number:

```haskell
invoice :: Sheet
invoice =
  Map.fromList
    [ ("total", \cell -> cell "net" + cell "tax"),
      ("tax", \cell -> cell "net" `div` 5),
      ("net", \cell -> cell "price" * cell "count"),
      ("price", const 20),
      ("count", const 3)
    ]
```

`const 20` is a formula that ignores its argument and gives 20.

- `values sheet` works out the number in every cell. A cell that isn't in the sheet counts
  as 0, as in a real spreadsheet.
- `whatIf changed number sheet result` answers a question: if the cell `changed` held
  `number`, what would the cell `result` hold?

Each cell must be computed only once, however many formulas read it.

A cell that depends on itself has no answer, and you don't need to handle that.

## The interface

```haskell
values :: Sheet -> Map Cell Int
whatIf :: Cell -> Int -> Sheet -> Cell -> Int
```

A `Map` is Clojure's map, with one type for all keys and one for all values. These
functions may be useful:

```haskell
Map.map             :: (a -> b) -> Map k a -> Map k b
Map.insert          :: Ord k => k -> a -> Map k a -> Map k a   -- replaces an old value
Map.findWithDefault :: Ord k => a -> k -> Map k a -> a
```

The core of `values` is one line. If yours is getting long, look at exercise 06 again.

## Run the tests

From `languages/haskell/`:

```bash
./check 03/08
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex08Spreadsheet.hs`.
