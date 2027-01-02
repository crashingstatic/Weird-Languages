# Exercise 08: Confirmed Findings

## What you're learning

A scanner that reports bugs which aren't there gets ignored after a week. So a serious tool
reproduces each finding before it reports it. But then somebody adds a second way to report,
or a `--fast` option, and a finding slips past the check.

You'll make that impossible. A finding is a *candidate* until it's been reproduced, and
that's part of its type. Only one function can make a confirmed one. The capstone reports its
crashes through this module.

## The problem

- `suspect` makes a candidate from a program, values for its inputs, and the condition of
  the assert that they should break.
- `confirm` runs the program on those values with `runOrdinary`, from 07/08. It gives a
  confirmed finding only if exactly this assert fails. Breaking another assert, or reading a
  variable that isn't there, doesn't count.
- `report` gives this text. It only takes confirmed findings.

  ```
  Crash confirmed: len = 42, off = 23
    assert(end <= 64) failed
  ```

You can assume that a program has at least one input, and that it stops for these values.

**Then try to forge one.** Outside this module, nobody may be able to get a confirmed finding
without `confirm`. The constructor isn't exported, so that way is closed. But a finding's
status exists only in its type. In memory, a candidate and a confirmed finding look the same,
and there's a function that makes use of that.

Find it, and forge a finding in `./check --ghci 08/08`. Start with this line. After it, GHCi
sees only what you export, like any other module:

```
ghci> :module A08.Ex08ConfirmedFindings
```

Then close the hole with one line. Search for: Haskell `Data.Coerce`, role annotations.

One more question: if `Finding` were a record, would it be safe to export the names of its
fields?

## The interface

```haskell
suspect :: Program -> [Int] -> Cond -> Finding Candidate
confirm :: Finding Candidate -> Maybe (Finding Confirmed)
report  :: Finding Confirmed -> String
```

Add each function to the export list at the top, or the tests won't see it.

## What's left

`unsafeCoerce` and `unsafePerformIO` still get around everything. They have "unsafe" in their
names so that a reviewer, or a one-line search, can find them.

## Run the tests

From `languages/haskell/`:

```bash
./check 08/08
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex08ConfirmedFindings.hs`.
