# Exercise 07: Two Readings

## What you're learning

A web service fetches pages for its users. To be safe, it first looks at the address, and it only
allows the host `good`. Then it hands the address to a library that fetches the page. So there are
**two programs that read the same text**, and each has its own idea of what an address looks like.

If there's one address that they read differently, an attacker can get anywhere. People look for
these by hand, or by throwing millions of random strings at both, as QuickCheck would. Most random
strings aren't even addresses. **What can you ask instead, if you have a grammar for each reader?**

## The problem

An address is a list of tokens (we leave out `http://`). There are five: the names `good` and
`evil`, and the symbols `@`, `#` and `/`.

In a real address, `ann@good` means "log in to good as ann". `/` begins the path, and `#` begins a
part that's only for the browser. These are the two readers, as their documentation describes
them:

**The checker.** An address begins with a host. There may be a name and an `@` in front of it.
After the host, either it ends, or there's a `/` or a `#`, and after that anything.

**The fetcher.** Nobody told it about `#`. After the host, either the address ends, or there's a
`/`, and after that anything. In front of the host there may be anything that ends with an `@`, as
long as there's no `/` in it.

A host is always one name. Write a grammar rule for each. Then write the question:

- `disagreement(Checked, Fetched, Address)`: the checker reads the host Checked, the fetcher reads
  the host Fetched, and these are different. The shortest addresses come first.

Before you run it, try to find an address by hand.

## The interface

```prolog
checker(?Host)      % grammar rules
fetcher(?Host)
disagreement(?Checked, ?Fetched, ?Address)
```

`disagreement` never ends if there's no such address. `shortest` comes from 04/08.

## Hints

- `anything` is a rule for any list of tokens.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/07
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/07`.

## After it passes

You didn't look for an attack. You described two programs, and asked where they differ. A bug like
this one was found in real libraries, in programs where every part did what its author had in
mind.

[.solutions/old-way.pl](.solutions/old-way.pl) tries the tricks that somebody wrote down. It
proves that these four are harmless, and nobody would ship a test suite that proves more.
