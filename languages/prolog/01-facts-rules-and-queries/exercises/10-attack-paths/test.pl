:- use_module(exercise(01/10)).

% Ask a question as if a flaw had been fixed.
after_fixing(Program, Question) :-
    setup_call_cleanup(retract(a01_attack_paths:flawed(Program)), Question,
                       assertz(a01_attack_paths:flawed(Program))).

question("Can the printer lead to the payroll?", takeover(printer, payroll), yes).
question("Can the laptop lead to the database?", takeover(laptop, database), yes).
question("Can the printer lead to the database?", takeover(printer, database), no).
question("What falls if the printer does?", takeover(printer, T), set(T, [files, mail, payroll])).
question("What falls if the laptop does?", takeover(laptop, T),
         set(T, [database, files, mail, payroll, web])).
question("Does anything fall after the web server?", takeover(web, _), no).
question("From where could someone reach the payroll?", takeover(Start, payroll),
         set(Start, [files, laptop, mail, printer])).
question("From where could someone reach the database?", takeover(Start, database),
         set(Start, [laptop])).
question("And after the file server is fixed?", after_fixing(fileshare, takeover(Start, payroll)),
         set(Start, [files])).
