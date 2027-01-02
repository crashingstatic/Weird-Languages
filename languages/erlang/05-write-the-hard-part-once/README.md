# Aspect 05: Write the Hard Part Once

## What this teaches

Every server that you've written has two halves. One deals with processes, messages and what can go wrong with
them. The other knows about tickets, games or money, and is a plain function from a state to a state. Here,
you take them apart, and the first half is written once.

## Why it matters

Waiting, dying and answering the right one is hard, and most of the bugs are in there. If only one piece of
code does it, you can get it right once. What you add to it, every server has from then on.

And your program's own logic contains no processes any more. You can test it without starting one, run it
10,000 times with random questions, and put something around it that it doesn't know about. Erlang comes with
general halves that have been in use since the 1990s. They're called **behaviours**.

## SICP mapping

Section 1.3 is about functions that take and return functions. In 2.4.3, programs get new operations
without being changed. Section 3.1.1 has the bank account with a state of its own, which returns here as a
function and a value.

## Prerequisites

Aspects 01 to [04](../04-let-it-crash/). Exercises 09 and 10 use your 04/09 and 03/10.

## Vocabulary introduced

- **Server**: here, a pair of a state and a function `Handle(Question, State)`, which returns
  `{Answer, NewState}`
- **Behaviour**: a general half that comes with Erlang, such as `gen_server`
- **Callback**: a function that you write, and the general half calls
- **Call** and **cast**: a question that somebody waits for, and a message that nobody waits for
- **`gen_statem`**: a general half for servers that do different things in different states
- **Shrinking**: making a failure smaller, as long as it's still the same one

## Exercises

01 to 03 bring the notation. After that, 05 and 07 each show one thing more.

1. **Ticket Machine:** the other half is already there
2. **Wrap Anything:** counting and undo, for servers that know nothing about it
3. **Leaderboard:** two small additions, and nothing works any more
4. **Death Notice:** slow, or dead?
5. **Back to Before:** every server gets transactions
6. **Swap the Rules:** new rules for a running server
7. **Not Now:** things that come too early
8. **Run 17:** about once a month, it crashes
9. **The Few That Matter:** 40 questions, and most have nothing to do with it
10. **Relay:** a chat server whose clients may do what they like

## When you're done

You see the two halves in any server, in any language. You know what belongs into which, and you test the
second one without the first.

## Where to go deeper

- [OTP Design Principles](https://www.erlang.org/doc/system/design_principles.html): "gen_server Behaviour"
  and "gen_statem Behaviour"
- *Programming Erlang* (Armstrong), the chapter "Introducing OTP". It builds `gen_server` in four steps, and
  two of them are 05 and 06
- *Learn You Some Erlang for Great Good!* (Hébert), free online: "What is OTP?" and "Clients and Servers"
- *Structure and Interpretation of Computer Programs*, sections 1.3 and 3.1.1
