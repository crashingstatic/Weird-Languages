:- use_module(exercise(07/05)).
:- use_module(programs, []).

question("Why is flawed(oldmail) true?", why(programs, flawed(oldmail), P),
         bag(P, [because(flawed(oldmail), [])])).
question("Why is tea a bargain?", why(programs, bargain(tea), P),
         bag(P, [because(bargain(tea), [because(price(tea, 3), []), because(3 < 4, [])])])).
question("Why is cake a bargain?", why(programs, bargain(cake), _), no).
question("Why can the printer take over the mail server?",
         why(programs, takeover(printer, mail), P),
         bag(P,
             [because(takeover(printer, mail),
                      [because(step(printer, mail),
                               [because(connected(printer, mail), []),
                                because(runs(mail, oldmail), []),
                                because(flawed(oldmail), [])])])])).
question("What does the takeover of the payroll rest on?",
         ( why(programs, takeover(printer, payroll), P), rests_on(P, G) ),
         bag(G,
             [connected(printer, mail), runs(mail, oldmail), flawed(oldmail),
              connected(mail, files), runs(files, fileshare), flawed(fileshare),
              connected(files, payroll), password_on(files, payroll)])).
question("What can the laptop take over because of a password?",
         ( why(programs, takeover(laptop, X), P), rests_on(P, password_on(_, _)) ),
         set(X, [web, payroll])).
