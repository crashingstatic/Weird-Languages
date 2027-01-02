`Handle` is a value. So it can be part of the state, and replacing it is a question like any other. The
server from 05 doesn't know that it holds two things, and nothing about rules. And since the swap is a
question, you get the rest for free: it waits in line, it can't happen in the middle of another one, and if
`Convert` crashes, there was no swap.

It's the same trick as in 02, where a server was put around a server. This time, what's inside can change.

If you start a new process, you need to tell everybody. Some are on their way to the old one while you do, and
their questions are lost. A pid that stays the same is worth a lot. In Erlang, it's the address, and not the
code behind it.

`sys:replace_state` changes the state of a running `gen_server`, mostly to repair something by hand. And in
07/07, you'll change whole modules while a program runs. They keep their state, and need a `Convert` too.
