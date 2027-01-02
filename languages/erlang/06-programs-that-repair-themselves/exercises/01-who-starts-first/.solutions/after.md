A supervisor stops its children in the reverse order. So you need only one list: each child relies on those
before it, from its first moment to its last. When the door lets the last customers pay, the till is still
there, and when the till brings its sum, so is the store. The music can be anywhere, because nobody needs it.

Nobody wrote down who needs whom. If the order is wrong, the till asks for a name that doesn't exist, and
crashes before the shop has opened. That's the best moment for it.

The number after `shutdown` is a question to you: what's lost if this process is killed in the middle of its
goodbye? For the music, nothing. For the others, it's money. A long time does no harm to a part that
finishes early.

Look at `part` once more. It returns only when the process is ready. That's why the next child can rely on
it. If it returned at once, the same list would work on most days.
