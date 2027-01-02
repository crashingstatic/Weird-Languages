**`leader`.** `table(Board)` is a question to the server, and here the server asks itself. It would have to
answer before it can go on, and it can't answer before it goes on. Newer versions of Erlang notice that, and
crash with `calling_self`. But if two servers ask each other, nobody notices, and both wait for five seconds.

So the functions of a `gen_server` module belong to two worlds. Those above `init` run in the caller's
process, and those below run in the server. They're next to each other in the file, and never in the same
place when the program runs. What both need goes into a plain function, such as `sorted`.

**`forget`.** `{noreply, State}` is allowed in `handle_call`. It means "the answer comes later", as in 02/08,
and then `gen_server:reply(From, Answer)` must send it. That's what `From` is for. If nobody ever does, the
caller waits for nothing. If there's really no answer, it's a `cast`. But then the caller also doesn't
know whether it has happened.

The five seconds are the default. In the next exercise you'll see why a number like that is never right.
