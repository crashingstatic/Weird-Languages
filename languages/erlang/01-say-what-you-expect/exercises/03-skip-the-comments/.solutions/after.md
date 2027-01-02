There's no variable that says "I'm inside a comment". The program is *in* `comment`, and that's how it
knows. Each function is a place where you can be, and a call takes you from one to the other. That
idea returns in the next aspect, where a process remembers everything in this way.

The beginning of a comment also fits the second clause of `strip`. But the first one fits, so the
second isn't looked at. The same rules in Prolog have more answers, and in one of them, the comment is
still there.

What does `strip` do if a comment never ends? Try it. The next exercise is about that.
