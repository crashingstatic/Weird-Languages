Killing the process that runs too long is the easy half. Its children don't know about it, and nobody
has a list of them. But each process gets its group leader from whoever started it. Put your own process
there, and everybody down to the last grandchild carries your mark. The group leader's real job is
printing for its group, so yours has to pass that on.

It also matters who does this work. If `run` cleaned up in the caller's process, nobody would do it after
the caller's death. So there's a guard, and it's told about everything: the end, the time, and the caller.

**A cage protects you from bugs, and not from attackers.** Code that wants to get out can choose another
group leader, kill your guard, or any other process. And if it creates a million atoms, the whole system
ends at once. For code from strangers, use a process of the operating system, and its limits.

You'll use `run` whenever something may hang or explode: jobs that kill every worker, in aspect 06, and a
crew that survives them, in aspect 07.

To think about: `Fun` may call `run` itself. Who cleans up if the outer one runs out of time?
