There's no table and no state. How far Ann has come is the line that her process is waiting in, and her name
is an ordinary variable. A new question is two more lines in the middle.

One event loop for everybody can do the same, and you've seen that it passes nearly everything. But all
clients share its time. Each place that might take long has to be found and turned into another state, and
if you miss one, everybody waits. Here, only Ann does. That's the price of her own process: about 2.7 KB.

What comes too early isn't a special case. If the next packet is there already, `hear` doesn't wait. What
nobody has asked for yet stays in the mailbox, or goes back to the caller.

Go's goroutines and Java's virtual threads let you write the same script. Aspect 04 is about what
they can't do: end Ann's conversation from outside, at any point, without harm to anyone else.

Some questions are open. What if Ann connects, and never says a word? You have the clock and 07 for
that. And what if `Check` crashes? In 05/10, this becomes a server on a real network.
