# Exercise 09: Random Programs

## What you're learning

Soon you'll write a parser, three interpreters and a bug finder for your language. The best
test for all of them is a random program. Csmith tests C compilers this way, and has found
hundreds of bugs in GCC and Clang.

A useful random program isn't random text. It has to make sense, and it has to get
somewhere. If most programs stop at a missing variable, your tests only ever see the first
line.

## The problem

Replace the four blanks. PROBLEM 05/06 has a table of recipes, and 05/08 explains `<$>` and
`<*>`. You'll also want `pure x`, a recipe that always gives `x`.

**`exprs names`** and **`conds names`** make expressions and conditions that use only those
variables.

- Use small numbers, about -3 to 12. If they're large, a condition such as `a == b` is
  almost never true.
- Stop the expressions from growing forever. Passing a depth that goes down works well.

**`programs`** makes programs with the inputs `a` and `b`.

- They never read a variable that may not have a value. They may assign a new one, `c`, and
  the statements after that may read it. But what's assigned inside a block may never have
  happened, so the statements after the block can't count on it.
- There are short programs and long ones, with every kind of statement, and blocks inside
  blocks. Up to 5 statements on the outside is plenty.
- Some loops go around at least twice and then stop. With a random condition and a random
  body, that almost never happens: a loop runs never, or once, or forever. So make some
  loops that count, such as `while (a < 4) { b = ...; a = a + 1; }`.

**`wellScoped`** checks a finished program: can it never read an unassigned variable,
whichever way it goes? After an `if`, a variable surely has a value if both blocks assigned
it, or if it had one before.

The `Arbitrary` instances in the starter are done. They use your functions, and
`shrinkExpr` from exercise 07.

Look at your programs before you trust them:

```
$ ./check --ghci 05/09
ghci> sample programs
```

## The interface

```haskell
exprs      :: [Name] -> Gen Expr
conds      :: [Name] -> Gen Cond
programs   :: Gen Program
wellScoped :: Program -> Bool
```

The constructors of `ArithOp` and `RelOp` can be listed with `[minBound ..]`, because the
types derive `Enum` and `Bounded`.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/09
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex09RandomPrograms.hs`.
