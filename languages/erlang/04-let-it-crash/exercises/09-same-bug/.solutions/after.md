The message alone is wrong in both directions. `{badmatch, {error, {no_price, pizza}}}` has the pizza
in it, so each unknown item looks like another bug. And two functions that make the same claim crash with
the same message.

The whole stack is wrong, too. It says how you got there, and there are many ways to the same bug.
What's left is one call: the innermost one that's yours. Page 0 and page 9 crash in two different
functions of `lists`, but nobody will repair `lists`.

The line helps within one version of a program. In the next version, someone adds a comment at the top,
and every bug looks new. Services that collect crash reports use the function and the text of the line.

Most languages have stack traces. What's different here is where they arrive: in another process, as
plain data, and after the crash is over. So a program can look at them, and decide what to do. In
aspect 06, one of yours will ask: is this the same crash again?
