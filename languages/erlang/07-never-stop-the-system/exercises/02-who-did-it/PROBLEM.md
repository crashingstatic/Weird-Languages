# Exercise 02: Who Did It

## What you're learning

You can look at a process while it runs. You can also be told whenever somebody calls a certain function.
Nobody has to change the program for that, and it goes on while you watch.

## Notation

Who deletes files in this system? This is how you'd find out:

```erlang
Session = trace:session_create(my_trace, self(), []),       % the trace goes to this process
trace:process(Session, Editor, true, [call]),               % watch the calls of the process Editor
trace:function(Session, {file, delete, 1}, Pattern, []),    % but only of this function
```

`Editor` is a pid. Instead of one, there's also `all`. And `Pattern` says what you want to know:

```erlang
Pattern = [{['_'], [], [{message, {caller}}]}]
```

That's a list with one triple. It begins with a pattern for the arguments. `'_'` fits everything, and a
value fits itself. Then there's a list of conditions, which is empty here. The last list says what should
be in the message besides the call: here, the function that called it. You get this message for each call:

```erlang
{trace, Pid, call, {file, delete, ["notes.txt"]}, {editor, close, 1}}
```

## The problem

A shop has a module `shop_prices`, and `shop_prices:set(Item, Price)` changes a price. Hundreds of prices
change every minute. About once a minute, something sets one of them to 0.

Three modules set prices. They were written by three different people, and each of them is sure that it's
one of the others. None of the modules may be changed or stopped, because the shop is open.

The starter runs `Fun`, and watches meanwhile. `Fun` is a minute in the life of the shop, and the work is
done by processes that have been there all along. Fill in the blanks. You only want to hear about the
calls that matter.

## The interface

```erlang
culprits(Fun)   % [{Module, Function, Arity}], the functions that set a price to 0 while Fun ran
```

Search for: `trace:session_create`, match specification.

## Run the tests

From `languages/erlang/`:

```bash
./check 07/02
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 07/02`.
