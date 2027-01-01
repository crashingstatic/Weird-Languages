# Exercise 08: Parser Core

## What you're learning

A parser is a value that says how to read something. Small parsers are combined into larger
ones, so the parser for a language ends up looking like its grammar. There's no generator,
and no separate grammar file.

In this exercise and the next two, you'll write a parser for your whole language. This one
is about the parts. In the Clojure module, the parser for your Lisp was given, and you filled
in one piece. This time you write all of it.

A `Parser a` is a function from a text to an `a` and the text that's left:

```haskell
newtype Parser a = Parser {runParser :: String -> Maybe (a, String)}
```

Compare that with `State` from exercise 04 and with `Maybe`. It's both at once: the text is
the state, and any step can fail.

## The problem

**The instances.** `pure` reads nothing. `>>=` runs the first parser, then the next one on
the text that's left. `empty` always fails. `a <|> b` tries `a`, and if that fails, tries `b`
on the *same* text.

Once these work, `many p` (zero or more) and `some p` (one or more) work too. They come with
`Alternative`.

**The small parsers.**

| Parser | Reads |
|---|---|
| `satisfy test` | one character that passes the test |
| `token p` | what `p` reads, and any spaces or line breaks after it |
| `symbol "<="` | exactly this text |
| `number` | one or more digits, as an `Int` |
| `word` | a letter, and then any number of letters and digits |
| `keyword "if"` | exactly this word, so not the start of `iffy` |
| `name` | a word that isn't in `reserved` |

(`symbol`, `keyword` and `name` have nothing to do with the Clojure functions of those names.)

All but `satisfy` and `token` skip the spaces *after* what they read. If every token does
that, no parser ever has to expect a space.

## The interface

```haskell
satisfy :: (Char -> Bool) -> Parser Char
token   :: Parser a -> Parser a
symbol  :: String -> Parser String
number  :: Parser Int
word    :: Parser String
keyword :: String -> Parser ()
name    :: Parser String
```

Some tools you may want:

- `a <* b` does both and keeps the result of `a`. `a *> b` keeps the result of `b`.
- `guard condition` works in every `Alternative`. In a parser, it fails if the condition is
  false.
- `traverse` does something for every character of a text.
- `read` turns a text of digits into an `Int`.

Don't give `many` a parser that can succeed without reading anything. It would go on
forever.

## Run the tests

From `languages/haskell/`:

```bash
./check 06/08
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A06/Ex08ParserCore.hs`.
