# Haskell design prototype

This code shows that the plan in `../ASPECTS.md` and `../CAPSTONE.md` works: the
modules students build in each aspect fit together, and they add up to a working
capstone. It is for course authors, not students.

```bash
cabal update                              # first time only
cabal run -v1 test:checks                 # the shared modules and the capstone
cabal run -v1 test:payoffs                # the "much easier in Haskell" exercises
```

Tested with GHC 9.10.3 and cabal 3.16.1.0.

| File | Built in |
|------|----------|
| `Store.hs` | Aspect 01 |
| `Syntax.hs` | Aspect 02 |
| `Tree.hs` | Aspect 03; its `Monad` instance in aspect 06 |
| `Domain.hs` | Aspect 04; the `Interval` type in aspect 03 |
| `test/Checks.hs` | Aspect 05 (generators and properties) |
| `Parser.hs` | Aspect 06 |
| `Machine.hs` | Aspect 07 |
| `Symbolic.hs` | Capstone, using aspect 08's confirmed findings |

Use the types and names here when writing exercises, so later aspects fit. The
bodies are only a starting point: solutions still need the comments and the
simpler style the course asks for. For example, aspect 02 students haven't met
`<$>` yet. Delete this directory once the capstone's reference solution exists.

Not covered here: capstone milestone 1's check for unassigned variables, and
milestone 8's parallel search. The worker pool it needs is tested in `Payoffs.hs`.
