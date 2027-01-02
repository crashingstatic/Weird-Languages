# Exercise 08: Poison Job

## What you're learning

Sometimes it isn't the worker that's broken. It's the work. Then every new worker dies of the same thing.

## The problem

Strangers upload files, and a virus scanner looks at them before anybody else does. The scanner needs two
seconds to load what it knows about viruses, no matter how many files it looks at afterward. So it gets many
at once:

```erlang
Scan(["cat.jpg", "invoice.doc", "dog.jpg"])   % [clean, virus, clean]
```

It gives you all verdicts, or none. And there are files that no scanner survives. Some are broken, and some
were built for this. They crash it, or kill the process, or keep it busy forever, or make it fill the whole
memory. You don't know which file it was.

Last week, somebody uploaded one of these. A supervisor started the scanner again, the scanner took the same
files, and that's how it spent the night. In the morning, nobody's files had been looked at.

- Every file that the scanner can look at gets its verdict. Your `cage` (04/10) knows when it can't.
- The others go to a human, with the reason.
- Sometimes a scanner crashes without any reason. No file may go to a human because of a single crash.
- Time is short. With three bad files among a thousand, you may start the scanner 200 times, and not a
  thousand times.
- A thousand good files may be too much for the memory, although each alone is harmless. That's no reason to
  bother a human.

## The interface

```erlang
run(Scan, Files, #{time => Ms, memory => Bytes})   % {Verdicts, DeadLetters}. The limits are for each start
```

`Verdicts` are in the order of the files. `DeadLetters` is a list of `{File, Why}`, in the same order, where
`Why` is what your `cage` has said about it.

Search for: poison message, dead letter queue, group testing.

## Run the tests

From `languages/erlang/`:

```bash
./check 06/08
```

This one uses your 04/10. If it isn't finished, add `--use-solutions`. Write your code in
[starter.erl](starter.erl). To try it out yourself, run `./ask 06/08`.
