# Aspect 03: Waiting for the Right Message

## What this teaches

A mailbox isn't a queue that you have to work through. `receive` says what it's waiting for, and everything
else stays where it is. In this aspect, you use that to put answers in order, to give up after some time, to
prefer what's urgent, and to write a conversation as a script.

## Why it matters

Between two processes, nothing is certain except that messages from one to the other arrive in the order in
which they were sent. An answer may come late, too early, or not at all. Much of the trouble with programs
that do several things at once begins here. So does much of what's elegant about Erlang.

Time enters, too. From exercise 07 on, nothing here waits for a real clock any more: you write your own, and
your tests decide how late it is. The rest of the course relies on that.

## SICP mapping

Sections 3.4.1 and 3.4.2: what can go wrong when things happen at the same time, and a transfer between two
accounts. SICP uses serializers, which are locks. Exercise 09 has none.

## Prerequisites

Aspect 02. Exercise 10 also uses `read_a_header` and `frames` from aspect 01.

## Vocabulary introduced

- **Selective receive**: taking the first message that fits, and not the first one
- `after`: what to do if nothing that fits has come for some time
- `make_ref()`: a value that exists only once, so that an answer finds its question
- **Deadline**: a moment at which something must be finished, and not a duration
- **Deadlock**: everybody waits for somebody else
- **Clock**: a process that says how late it is

## Exercises

01 and 03 bring new notation for messages, and 02 for time. The others bring none.

1. **Pick What You Need:** parts for several bikes arrive, in any sequence
2. **Newest Only:** a display that's slower than its sensor
3. **Whose Answer?** Two answers that look the same
4. **All at Once:** a page with ten parts, which takes five seconds too long
5. **Late Answer:** a piano for 3 euros
6. **An Hour in a Millisecond:** a clock for the rest of the course
7. **Whole Deadline:** how to block a web server with hardly any data
8. **Urgent First:** stop the printer, now
9. **Two Transfers Meet:** Ann pays Bob while Bob pays Ann
10. **Conversation:** somebody connects to a chat server

## When you're done

You don't ask in which order messages come, but which one you need now. You know that giving up doesn't
call back an answer that's on its way. And you never again write a test that sleeps.

## Where to go deeper

- *Learn You Some Erlang for Great Good!* (Hébert), free online: "More On Multiprocessing" has selective
  receive, and what it costs
- [Erlang Reference Manual](https://www.erlang.org/doc/system/ref_man_processes.html): "Processes", with
  process aliases and the order of messages
- *Structure and Interpretation of Computer Programs*, sections 3.4.1 and 3.4.2
