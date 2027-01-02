`after 0` doesn't mean "wait for a very short time". `receive` looks through the whole mailbox first, and only
if nothing in it fits, `after` has its turn. So with 0, you ask a question: is there one *now*?

A small number such as 1 or 10 seems to work just as well. Then each picture takes a little longer, and if
the sensor is faster than your number, `newest` never returns.

Haskell's 08/06 and Clojure's 06/08 had to be careful about the moment between looking and waiting,
because something could arrive in between. Here, looking and waiting are the same thing.

You can now wait for a certain message (01), look without waiting, and wait for some time. The next
exercises are about whether what you get is really what you've waited for.
