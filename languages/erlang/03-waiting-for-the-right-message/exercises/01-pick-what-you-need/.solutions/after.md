The mailbox is the shelf. `receive` doesn't take the next message. It takes the first one *that fits*, and
leaves the others where they are, in the same order. So your program can ask for the wheels first,
although the saddle has been there for an hour. In which sequence things arrive, and in which you deal
with them, are two separate questions.

The same pattern, `{frame, Number, Frame}`, stands in `build` and in `next`, and means two things. In
`build`, `Number` has a value, so the pattern is a claim about it, like in 01/01. In `next`, it's a hole.

In most languages, a queue gives you its first element, and you have to do something with it. For the
bikes, that would be a table of orders with half their parts. Then you ask after each part whether a bike
is complete by now.

To think about: a part for order 9 comes, and nobody ever builds 9. Where is it in a week?
