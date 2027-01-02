There's one line for "too early", and it's the same in every state: `postpone`. The event goes back into the
line, and after each change of state, `gen_statem` tries it again. Each function only says what's possible *in
this state*.

Without that, you need a buffer, and somebody has to go through it after every change. It's easy to do that
once. But if an event from the buffer changes the state, then one that you've just skipped may be possible
now, and you have to begin again. In the test, Ann stands in front of an open door, and nobody looks at her.

You've met this idea in 03: a `receive` that doesn't fit leaves the message in the mailbox. If you wrote three
loops that each wait for what they need, that was a good solution too. But a `gen_server` takes every message
out of the mailbox as it comes, so it can't do that. `gen_statem` gives it back to you.

What's postponed is never forgotten. If someone sends a typing mistake, such as `opne`, it stays until the
end, and is tried again after each change. To think about: who should notice?
