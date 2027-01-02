There's only one turn, and it's a message. Whoever has it may speak, and then sends it on. Since there's
no second one, the two can't speak at the same time. That's all it takes to keep two processes in order,
and nothing else would: each has its own pace, and you can't rely on who is faster.

Both players wait first, so somebody has to begin. If nobody does, both wait forever. Nothing crashes
then, and no message appears. In the next aspects, you'll meet that kind of silence again.

Did you notice how the two got to know each other? The first player is started before the second one
exists, so it can't know its pid. It gets it later, in a message. A pid is a value like any other.

The last `your_turn` goes to a process that has already finished. That isn't an error. The message is
thrown away, and nobody is told. Remember this one for aspect 04.
