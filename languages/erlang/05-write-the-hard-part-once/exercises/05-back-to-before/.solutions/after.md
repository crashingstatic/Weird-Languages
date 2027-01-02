The guarantee that C++ programmers work for, method by method, is one word here: `State`. It's still what it
was before the question, because nothing could change it. So every server has transactions now, and nobody
who writes a `Handle` has to do anything for it. In 01/06, you did it for one batch of payments.

`gen_server` doesn't do this. If a callback crashes, the server dies. You know why from aspect 04: if
something impossible has happened, you don't know what else is wrong.

So who's right? It depends on where the wrong thing is:

- The *question* was nonsense: the state from before is as good as ever. Go on.
- The *state* is already broken, and this question was only the first to notice. Then you go back to a broken
  state, and every question crashes from now on. That's 04/04.

Here, nobody can tell the two apart. A server that dies and starts with a fresh state repairs both, but
forgets everything.

To think about: what if `Handle` has sent a message before it crashed?
