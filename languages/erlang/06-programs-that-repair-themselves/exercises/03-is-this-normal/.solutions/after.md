`permanent` always comes back, `temporary` never, and `transient` only if the end wasn't normal. So everything
depends on what "normal" means, and that's an agreement: `normal`, `shutdown` and `{shutdown, Anything}`.

The backup wants to say something on the way out. `exit(42)` is heard by everybody who watches, and the
supervisor takes it for a crash: 42 is no reason that it knows. So it starts the backup again, and when that
one has copied its 42 files, again. `{shutdown, 42}` says both at once: here's a number, and it was meant to
end like this.

The web server comes back even if it ended normally. For a process that should never end, a normal end is a
mistake, too.

`temporary` is honest. Some work isn't worth a second try, and a supervisor that retries everything makes
things worse for a partner who's already in trouble.
