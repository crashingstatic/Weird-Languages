# Exercise 10: Parse Programs

## What you're learning

You now have everything a parser for a whole language needs. In C, it would take a few
hundred lines. Here it takes about twenty, and they look like the grammar.

You'll also see what your work in aspect 05 was for. One test takes 300 random programs,
turns each into text, reads the text, and checks that the same program comes back.

## The problem

Write a parser for this grammar:

```
program    =  [ "input" name, then any number of  "," name  ";" ]  any number of statements
statement  =  name "=" expression ";"
           |  "if" "(" condition ")" block [ "else" block ]
           |  "while" "(" condition ")" block
           |  "assert" "(" condition ")" ";"
block      =  "{" any number of statements "}"
```

Square brackets mark parts that can be missing. An `if` without an `else` has `[]` as its
second block, and a program without an `input` line has no inputs.

`parseProgram` reads a whole text. There may be spaces before the first word. If anything is
left at the end, the text isn't a program, and the answer is `Nothing`.

Then run a program from its source, for the first time:

```
$ ./check --ghci 06/10
ghci> import A02.Ex09Statements
ghci> Just p = parseProgram "input n; i = 0; while (i < n) { i = i + 3; }"
ghci> run (body p) [("n", 7)]
Right [("i",9),("n",7)]
```

## The interface

```haskell
statement    :: Parser Stmt
parseProgram :: String -> Maybe Program
```

If the law about random programs fails, look at the counterexample. The mistake can be in the
parser or in your `render` from 04/08.

## Run the tests

From `languages/haskell/`:

```bash
./check 06/10
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A06/Ex10ParsePrograms.hs`.
