# Exercise 05: Print with the Same Rules

## What you're learning

A web address can carry data: `?name=ann&city=rome`. Somewhere there's code that reads this, and
somewhere else there's code that writes it. When they disagree, someone's data changes on the way.

If you did the Haskell module, you know one answer. You write two functions, and then a law that
ties them together:

```haskell
parse (render query) == Just query
```

A tool tries the law on random queries. That's a good answer, and it needs three things: a parser,
a printer and a law. **Here you write the grammar, and there's nothing left for it to disagree
with.**

## The problem

Write a grammar rule `query(Pairs)`. Pairs is a list of `Name=Value`, with at least one of them.
In the text there's an `=` in each pair and an `&` between two pairs. Names and values are lists
of codes. They can be empty, and they can't contain `&` or `=`.

```
?- phrase(query(Pairs), `name=ann&city=rome`).
Pairs = [`name`=`ann`, `city`=`rome`].

?- phrase(query([`name`=`ann`, `city`=`rome`]), Text).
Text = `name=ann&city=rome`.
```

There must be exactly one answer in each direction, and then the search must end. If a name or a
value can't be written, there's no text for it.

**It will probably parse at the first try, and print forever.** Find out why before you change
anything.

**A question to think about:** the law in Haskell can be wrong, or it can be forgotten. What could
still go wrong here?

## The interface

```prolog
query(?Pairs)       % a grammar rule. Pairs or the text must be known.
```

## Hints

- Prolog takes the pieces of a rule from left to right. When printing, what does the first piece
  know about the text it's supposed to produce?
- If the meaning is in the head of the rule, it's known before the first character is.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/05
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/05`.

## After it passes

Say what the meaning looks like first, and then what the text looks like. When you're parsing,
that costs nothing: it's a shape with holes. When you're printing, it's everything.

[.solutions/old-way.pl](.solutions/old-way.pl) reads the text first and builds the result at the
end, as parsers do. It's a perfectly good parser. When it prints, it asks for "some characters,
then `=`", with nothing that says which characters or how many. It even finds the right text, and
then it goes on to look for longer ones.
