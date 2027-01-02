:- use_module(exercise(05/07)).

question("Which host does the checker read in good / evil?", phrase(checker(H), [good, /, evil]),
         set(H, [good])).
question("Which host does the checker read in good @ evil?", phrase(checker(H), [good, @, evil]),
         set(H, [evil])).
question("Which host does the checker read in good # evil?", phrase(checker(H), [good, #, evil]),
         set(H, [good])).
question("Which host does the fetcher read in evil @ good / evil?",
         phrase(fetcher(H), [evil, @, good, /, evil]), set(H, [good])).
question("Can the fetcher read good # evil?", phrase(fetcher(_), [good, #, evil]), no).
question("Which host does the fetcher read in good / @ evil?",
         phrase(fetcher(H), [good, /, @, evil]), set(H, [good])).
question("Which address looks good, and goes to evil?", disagreement(good, evil, Address),
         first(Address, [good, #, @, evil])).
question("Is there one with three tokens?", ( length(Address, 3), disagreement(_, _, Address) ),
         no).
question("Which are the shortest two, for any hosts?", disagreement(_, _, Address),
         take(2, Address, [[good, #, @, evil], [evil, #, @, good]])).
