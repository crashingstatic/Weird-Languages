Giving up is easy. But the answer is still on its way, and you can't call it back.

With a reference on each question, a late answer never fits again, so nobody gets a wrong price. In an HTTP
client, that would be the end of it: what nobody waits for is thrown away. In Erlang, it stays in the
mailbox for as long as the process lives. And each `receive` has to step over all of them.

The messenger has a mailbox of its own, and takes it with it when it ends. Whatever comes after that
goes to a process that isn't there any more, which is no mistake (02/01). A process is more than something
that runs. It's also a place where you can put things and get rid of all of them at once.

Since Erlang 24, there's a shortcut. `alias([reply])` makes an address that works for a single answer. The
server sends to it, and after `unalias`, nothing arrives there any more. That still leaves the moment
in which the answer comes just before you take the address away:

    unalias(Alias),
    receive {Alias, Answer} -> {ok, Answer} after 0 -> too_late end

To think about: you've given up, but the server hasn't. It's still working on your question, and everyone
else waits for an answer that nobody wants. Who could tell it?
