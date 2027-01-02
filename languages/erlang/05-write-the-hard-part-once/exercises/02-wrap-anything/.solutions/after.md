Undo, for any server, in a few lines. You didn't ask what the state is, or how to reverse a question. The old
state still exists, so you keep it.

In Java, you'd have to copy the object before every change, or write the reverse of every method. And where
would the code go? Here, the server is a value with the whole state in it, so a function can put something
around it.

The order matters. What's outside sees everything that goes in. If `counted` is outside, it also counts the
`undo`, and answers 4. If `undoable` is outside, then the count is part of the state that it takes back, and
one question has never happened. Neither is wrong, but only one is what you want for an invoice.

Your servers are stacked like functions with `comp`. Erlang's own `gen_server` is the general half once and
for all, and you'll meet it in the next exercise.
