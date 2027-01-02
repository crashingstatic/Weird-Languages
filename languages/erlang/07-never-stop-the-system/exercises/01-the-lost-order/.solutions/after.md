In most languages, a program has to be built for questions like this one: with log lines, counters, and a
page for administrators. Whatever nobody thought of, you can't ask. Here, you asked two hundred processes
that were written without any of it, and that couldn't even have answered.

The mailbox and the notes are data, as they are. The third one, `backtrace`, is a dump of the stack. It
shows values that the process still needs, and nothing else. If the order isn't there, the function may
simply be done with it.

All of this also means that there are no secrets between processes. Anyone in the system can read your
mailbox.

In a real system, a process may end while you look. Then `process_info` is `undefined`, and your claim
about the pair is wrong. Exercise 06 has to live with that.
