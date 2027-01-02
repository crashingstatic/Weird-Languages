Any two of three have at least one in common with any other two. So if two have stored a value before `write`
returns, whoever asks two will meet somebody who has it. The version says which of the two answers that is.
Nobody has to know who's missing, or why. This is called a quorum.

The second rule is the sneaky one. A `write` that got only as far as one copy is neither done nor undone. Who
meets that copy reads the new value, and the next one may meet the other two. So a reader first makes sure
that two copies have what it's about to return. Reading has to write.

It's the same trick as in 06, with a version in place of a permit: an old message does no harm, because
everybody can see that it's old.

You had help: only one process writes. Two at once would choose the same version for different values. The
permit from 06 makes sure that there's only one, and the capstone puts the two together.
