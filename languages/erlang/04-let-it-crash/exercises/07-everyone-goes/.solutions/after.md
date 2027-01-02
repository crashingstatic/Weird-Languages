There isn't a line that stops the other nine. The eleven processes share one fate, and that's all. If one
crashes, the signal ends the leader, and the leader's end reaches the rest. The code only says what
happens if everything works.

The leader exists so that the caller isn't part of this. If the caller linked itself to the ten, it would
die with them, or it would have to trap exits, and then it gets news about links that it had before.

A link would also have ended the ten together with the caller, but in both directions. So the leader uses a
monitor for that one. In short: **a link if both should go, a monitor if one wants to know.**

This is called structured concurrency: whoever starts something also outlives it. Java is getting it under
that name, and Python has `TaskGroup`. There, each task is asked to stop, and it has to cooperate. Here, a
process that's busy in an endless loop goes as well.

It isn't perfect. `Fun` might trap exits, and then a link isn't enough. What would you add?
