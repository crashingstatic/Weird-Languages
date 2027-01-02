It was the import. It gets prices in cents and divides by 100, and for a chewing gum at 99 cents, that's 0.
On some days it was also the module that's always one cheaper than the competition.

Three things made this easy. You didn't have to know which process would do it, because `all` means
everyone. The pattern for the arguments works inside the system, so 300 ordinary prices cost next to
nothing and never reached you. And `{caller}` is information that no log line in `shop_prices` could have
given you: a function normally doesn't know who called it.

In other languages, you'd add a log line, release a new version, and hope that it happens again. Or you'd
attach a debugger, and stop the shop.

You'll find an older function that does the same, `erlang:trace`. It has one trace for the whole system, so
two people who look for two things at once get in each other's way. A session is yours alone.
