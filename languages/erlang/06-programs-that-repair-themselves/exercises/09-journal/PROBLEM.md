# Exercise 09: Journal

## What you're learning

A process can give its state to another one. But if the power fails, both are gone. What's left is what was
on the disk, and that may be half of what you wanted to write.

## Notation

```erlang
{ok, F} = file:open("bikes.txt", [read, write, binary]),   % creates the file if it isn't there
ok = file:write(F, <<"two wheels">>),                      % where the last read or write has ended
{ok, 4} = file:position(F, 4),                             % go to byte 4
{ok, Bytes} = file:read_file("bikes.txt"),                 % everything, without opening it first
ok = file:datasync(F)                                      % returns when it's really on the disk
```

Without the last one, the operating system keeps what you've written in memory for a while, up to half a
minute. No test here can see the difference, because you'd have to pull the plug. The next power failure can.

`term_to_binary` turns any Erlang value into bytes, and `binary_to_term` turns them back.

## The problem

In 01/09, an account was a list of what had happened, and everything else followed from it. Keep such a list
in a file. If the program starts again, it reads the list, and knows everything that it knew before.

**What you've said `ok` to is still there, and in the same order, whatever happens afterward.**

- The program can be killed at any time, without closing anything.
- The power can fail while you write. Then the file ends somewhere in the middle of what you were writing,
  after any byte. Or it's as long as it should be, and from some byte on, there's something else, such as
  zeros.
- Whatever was written in the meantime was only the new entry. So what was on the disk before hasn't
  changed, as long as you don't touch it. And since there may be a million entries, you can't write them
  all again each time.
- After such a failure, the program goes on with the same file, until the next one.

An entry can be any Erlang value, and some are large.

## The interface

```erlang
open(File)              % {Entries, Journal}: all entries in the file, the oldest first. [] if there's no file
write(Journal, Entry)   % ok, once it's on the disk
close(Journal)          % ok
```

A journal is used by the process that has opened it. What it is, is up to you.

Search for: write-ahead log, torn write, CRC.

**The capstone uses this one.** There, a program runs for a year, on machines that don't.

## Run the tests

From `languages/erlang/`:

```bash
./check 06/09
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 06/09`. The tests make files
in the folder for temporary files, and remove them.
