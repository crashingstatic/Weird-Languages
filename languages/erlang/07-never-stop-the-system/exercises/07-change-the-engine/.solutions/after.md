Four lines, and no garage closed. It works because aspect 05 split every server in two. The general half
waits for messages, and it's the same before and after. Your garage is only data and a few functions, and
there's a moment between two messages when nobody uses either of them. That's when you can exchange both.

Java can also exchange a method in a running program, but not the shape of an object that exists already.
The old state would be everywhere: in fields, in closures, in the middle of a loop. Here, it's in one place.

All servers have to stand still at the same moment, because they share the code. With a thousand of them,
that's still only milliseconds, and their customers wait and don't notice.

Most Erlang systems are restarted one machine at a time nowadays, and use this only where connections are
worth a lot: telephone calls, games, chats.

To think about: what if `code_change` crashes for one of a thousand garages? How do you get back? And what
happens if one garage asks another one something, just when you stop them?
