# Exercise 10: Monkey

## What you're learning

You've written systems that repair themselves. Do they? A kill at the right moment would show it, but which
moment is that?

## The problem

A payment takes 10 from Ann, and gives them to Bob. If the program dies and starts again, it must still have
happened once. This is how you'd test that in Java, for one moment:

```java
// in the payment itself, between two lines
if (Integer.getInteger("crash.at") == 2) Runtime.getRuntime().halt(1);

// in the test
Process first = new ProcessBuilder("java", "-Dcrash.at=2", "Payment", "accounts.db").start();
first.waitFor();
Process second = new ProcessBuilder("java", "-Dcrash.at=0", "Payment", "accounts.db").start();
assertTrue(second.waitFor(2, SECONDS));
assertEquals(90, balance("accounts.db", "ann"));
```

It needs a whole program for each try, because Java can't kill a thread. Most people don't do this. Some
companies let a program pull the plug on random servers during the day, and watch what happens.

Write a monkey that does it for any system. Here, a system is a function:

```erlang
fun(Step) ->
    ...          % starts some processes, which do something, and are replaced if they're killed
    ...          % each of them calls Step() between any two things that it does
    true         % or false: did it keep its promise?
end
```

Each call of a system is a new world, where nothing has happened yet. Unless somebody is killed, it always
makes the same steps in the same order. Usually, `Step()` does nothing. What it does in yours is up to you.

- The monkey finds the **first** step where a kill breaks the promise. That's always the process that makes
  this step. Step 1 is the first one of the whole system.
- A system can also crash after a kill. Or it waits forever for somebody who's gone. None of them needs more
  than a tenth of a second for its work, so after one second, you can be sure.
- In one run, only one process is killed.
- When the monkey is done, nothing that a system has started is left.

The tests have six systems, for a payment and for a shop. Read them, and guess which ones keep their promise
before you let the monkey loose.

## The interface

```erlang
test(System)   % holds, or {broken, Step}. Step is 0 if it's broken although nobody was killed
```

Search for: chaos engineering, crash consistency.

**The capstone uses this one.** There, it's your own system that it tests.

## Run the tests

From `languages/erlang/`:

```bash
./check 06/10
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 06/10`. There, `one_write()`
and `two_writes()` are systems from the tests. If you want to use your `cage` (04/10), and it isn't finished,
add `--use-solutions`.

**A question to think about:** Prolog's 08/09 tried every small list, and your monkey tries every kill. When
it says `holds`, what can still go wrong?
