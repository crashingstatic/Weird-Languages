# Exercise 04: Finish My Sentence

## What you're learning

When you press Tab after `git comm`, a shell script answers. It knows all commands and options of
git, thousands of lines of them, and it doesn't share a single one with git's own parser. Someone
keeps the two in step by hand.

A parser takes a finished text and says yes or no. But a grammar never said that the text has to
be finished. **What does it say about a text that has a hole at the end?**

## The problem

Write a grammar for four commands. A line is a list of words.

| Line | Meaning |
|------|---------|
| copy *file* to *folder* | `copy(File, Folder)` |
| move *file* to *folder* | `move(File, Folder)` |
| delete *file* | `delete(File)` |
| list folder *folder* | `list(Folder)` |

The files and folders are in the starter. Then write:

- `next_word(Start, Word)`: the words in Start can be the beginning of a command, and Word can be
  the word after them.
- `finished(Start, Command)`: Command is one that begins with the words in Start.

The same answer may come up several times.

`joined` from 03/02 is imported. If you want to use `append/3` from the library, that's the same
thing.

## The interface

```prolog
command(?Command)                 % a grammar rule
next_word(+Start, ?Word)
finished(+Start, ?Command)
```

## Hints

- What do you know about the complete line? It's Start, and then what?
- Don't change the grammar for this. You don't need to know how it works inside.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/04
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/04`.

## After it passes

There's no code for completing anything. You asked the parser about a line that isn't finished,
and it told you what would finish it. Add a fifth command, and both work with it.

[.solutions/old-way.pl](.solutions/old-way.pl) uses the same grammar as a parser. It puts each
word that it knows behind the start of the line, and checks whether that's a command. So it only
finds the *last* word. To see what's missing in the middle, it would have to guess the rest as
well.
