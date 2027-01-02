`try ... after` is as helpless as `finally`. Whoever wants to save something on the way out needs a way out,
and `kill` has none.

So the total has to be somewhere else *before* anything happens: with a process that only adds numbers, and
never calls code that it doesn't trust. You drew a line through your state. On one side there's what you can
get again, such as a connection or a cache. On the other there's what nobody can give you back. Erlang people
call the second part the error kernel, and try to keep it as small as possible.

Who says `{ok, Total}`? If it's the process that asked the bank, it may die after the total has changed, and
before it says so. In the solution, whoever has the total also gives the answer. So the two can't disagree.

It took no disk and no second program, because processes in Erlang share nothing. But they live in the same
program. If the library fills the memory of the whole machine, the operating system kills both. So give the
one that asks the bank a limit, as in your cage (04/10).

And if the power fails, the total is gone. That's exercise 09.
