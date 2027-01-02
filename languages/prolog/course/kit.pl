:- module(kit, [check/0, ask/0]).
% The tools behind ./check and ./ask. You don't need to read this to do the course.

:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process), [process_create/3, process_wait/2]).
:- use_module(library(prolog_code), [pi_head/2]).

:- dynamic root/1, setting/1, blank/3, load_error/0, unwritten/2, once_only/3, grammar_rule/2.
:- prolog_load_context(directory, Here), file_directory_name(Here, Root), assertz(root(Root)).

% Collect garbage in this thread. With a second thread for it, Prolog sometimes froze at exit.
:- set_prolog_gc_thread(false).

% for each question
seconds(10) :- setting(milestone), !.
seconds(5).

% within(+Seconds, :Goal): once(Goal), or time_limit_exceeded. library(time) can do this too, but in
% version 11.0.4, about one in 500 programs that used it froze at exit: its thread can die while it
% holds a lock. This one has always ended before Prolog does.
:- meta_predicate within(+, 0).
:- dynamic running/1.
within(Seconds, Goal) :-
    thread_self(Main), flag(kit_limit, Id, Id + 1),
    setup_call_cleanup(
        ( assertz(running(Id)), thread_create(watch(Main, Seconds, Id), Watcher) ),
        once(Goal),
        sig_atomic(( retractall(running(Id)), thread_send_message(Watcher, done), thread_join(Watcher) )) ).
watch(Main, Seconds, Id) :-
    thread_self(Me),
    (   thread_get_message(Me, done, [timeout(Seconds)]) -> true
    ;   thread_signal(Main, kit:expired(Id)), thread_get_message(done) ).
expired(Id) :- ( running(Id) -> throw(time_limit_exceeded) ; true ).

% ---------------------------------------------------------------- finding files
% exercise(02/09) is exercise 09 of aspect 02. Files import each other by that name.
% exercise(08/07/programs) is the file programs.pl next to exercise 07.
% exercise(capstone/2) is milestone 2, and exercise(capstone/examples) is the file capstone/examples.pl.

folder(A/N, Folder) :- folders(A, Folders), member(Folder, Folders), numbered(N, Folder), !.

% The folders of an aspect's exercises, in order.
folders(capstone, Folders) :- !, root(Root), atom_concat(Root, '/capstone', Capstone), subfolders(Capstone, Folders).
folders(A, Folders) :-
    root(Root), subfolders(Root, Aspects), member(Aspect, Aspects), numbered(A, Aspect), !,
    atom_concat(Aspect, '/exercises', Exercises), subfolders(Exercises, Folders).
subfolders(Folder, Folders) :-
    directory_files(Folder, Names0), msort(Names0, Names),
    findall(F, ( member(Name, Names), sub_atom(Name, 2, 1, _, -), atomic_list_concat([Folder, /, Name], F), exists_directory(F) ), Folders).
numbered(N, Folder) :- file_base_name(Folder, Name), two_digits(N, Digits), sub_atom(Name, 0, 2, _, Digits).

two_digits(N, Text) :- format(atom(Text), "~`0t~d~2|", [N]).

file(E, File) :- setting(file(E, File)), !.
file(capstone/Name, File) :- atom(Name), !, root(Root), atomic_list_concat([Root, '/capstone/', Name, '.pl'], File).
file(A/N/Name, File) :- !, folder(A/N, Folder), atomic_list_concat([Folder, /, Name, '.pl'], File).
file(E, File) :-
    folder(E, Folder),
    (   setting(use_solutions(Last)), ( Last == all ; E @=< Last ) -> Name = '.solutions/solution.pl'
    ;   Name = 'starter.pl' ),
    atomic_list_concat([Folder, /, Name], File).

:- multifile user:prolog_load_file/2, user:term_expansion/2, user:message_hook/3, prolog:message//1.
:- dynamic   user:prolog_load_file/2, user:term_expansion/2, user:message_hook/3.

user:prolog_load_file(Module:exercise(E), Options) :-
    (   file(E, File) -> load_strictly(Module:File, Options)
    ;   print_message(error, format("There is no exercise ~w.", [E])) ).

% 01/04 or capstone/3, for people to read
number_of(A/N, Text) :- ( A == capstone -> Text0 = A/N ; two_digits(A, A2), two_digits(N, N2), Text0 = A2/N2 ), format(atom(Text), "~w", [Text0]).

% Warn about names that appear once in a student's rule, but not in a test's questions.
load_strictly(Module:File, Options) :-
    ( catch(setup_call_cleanup(open(File, read, In), read(In, (:- module(_, Exports))), close(In)), _, fail) ->
        forall(member(Name//A, Exports), assertz(grammar_rule(Name, A)))
    ;   true ),
    '$style_check'(Old, Old), style_check(+singleton),
    call_cleanup(load_files(Module:File, Options), '$style_check'(_, Old)).

% ---------------------------------------------------------------- blanks
% To Prolog, ___ is a variable like any other, so a blank would match anything. Instead, a
% clause with a blank in it raises an error when a question reaches it.

user:term_expansion(Term, New) :-
    prolog_load_context(variable_names, Names), memberchk('___'=_, Names),
    source_location(File, Line), retractall(kit:once_only(File, Line, _)),
    (   Term = (:- _) -> assertz(kit:blank(directive, File, Line)), New = []
    ;   assertz(kit:blank(rule, File, Line)),
        kit:head(Term, Name, Arity), functor(Head, Name, Arity), New = (Head :- throw(blank_left(File, Line))) ).

head((H, _ --> _), N, A) :- !, functor(H, N, A0), A is A0+2.
head((H --> _), N, A) :- !, functor(H, N, A0), A is A0+2.
head((H :- _), N, A) :- !, functor(H, N, A).
head(H, N, A) :- functor(H, N, A).

% Remember which names are grammar rules, to call them message//1 and not message/3.
user:term_expansion((Head0 --> Body), _) :-
    ( nonvar(Head0), Head0 = (Head, _) -> true ; Head = Head0 ), kit:grammar((Head, Body)), fail.

grammar(B) :- var(B), !.
grammar(B) :- member(B, [(X, Y), (X ; Y), (X | Y), (X -> Y)]), !, grammar(X), grammar(Y).
grammar(\+ B) :- !, grammar(B).
grammar(B) :- callable(B), \+ B = {_}, \+ B = call(_), \+ B = [_|_], functor(B, Name, A), !, assertz(grammar_rule(Name, A)).
grammar(_).

shown(Name/A, Name//A2) :- A2 is A-2, grammar_rule(Name, A2), !.
shown(PI, PI).

prolog:message(blank_left(File, Line)) --> { kit:blank_text(File, Line, Text) }, [Text-[]].

blank_text(File, Line, Text) :-
    ( numbers(File, Exercise), \+ setting(testing(File)) -> format(atom(Text), "There's still a blank (___) in ~w, on line ~d.", [Exercise, Line])
    ; format(atom(Text), "There's still a blank (___) on line ~d.", [Line]) ).

% ---------------------------------------------------------------- messages while loading

user:message_hook(error(undefined_export(M, PI), _), _, _) :- !, kit:not_written(M, PI).
user:message_hook(undefined_export(M, PI), _, _) :- !, kit:not_written(M, PI).
user:message_hook(_, error, _) :- assertz(kit:load_error), fail.
user:message_hook(singletons(_, Names), _, _) :- \+ kit:setting(live), source_location(File, Line), assertz(kit:once_only(File, Line, Names)).

not_written(M, PI) :- assertz(unwritten(M, PI)).

% ---------------------------------------------------------------- the tests
% A test file holds facts: question(Label, Goal, Expected). Expected is one of
%   yes, no           is there an answer?
%   set(X, List)      every X that the goal finds, in any order, repeated or not
%   bag(X, List)      the same, but the repeats must match too
%   list(X, List)     the same, and in this order
%   first(X, Value)   what X is in the first answer
%   take(N, X, List)  the first N answers, in this order
%   error(E)          it raises this error
%   work(N, Expected) as above, within N steps of work ("inferences")

user:term_expansion(question(Label, Goal, Expected), kit_question(Line, Label, Goal, Expected, Names)) :-
    prolog_load_context(variable_names, Names),
    prolog_load_context(term_position, Position), stream_position_data(line_count, Position, Line).

result(Goal, Expected, Result) :-
    seconds(Seconds),
    catch(( within(Seconds, run(Expected, Goal, Result)) -> true ; Result = [text("Failed.")] ),
          Error, explain(Error, Result)),
    abolish_all_tables.

run(work(N, Expected), Goal, Result) :- !,
    call_with_inference_limit(run(Expected, Goal, Result0), N, Status),
    ( Status == inference_limit_exceeded -> Result = [format("Stopped after ~D steps of work.", [N])] ; Result = Result0 ).
run(yes, Goal, Result) :- ( call(test:Goal) -> Result = [] ; Result = [text("Expected: yes"), text("Got:      no")] ).
run(no, Goal, Result) :- ( call(test:Goal) -> Result = [text("Expected: no"), text("Got:      yes"), answer(Goal)] ; Result = [] ).
run(set(X, Want), Goal, Result) :- !, answers(X, Goal, Got), sort(Got, G), sort(Want, W), compare_answers(W, G, Result).
run(bag(X, Want), Goal, Result) :- !, answers(X, Goal, Got), msort(Got, G), msort(Want, W), compare_answers(W, G, Result).
run(list(X, Want), Goal, Result) :- !, answers(X, Goal, Got), same(Want, Got, Result).
run(take(N, X, Want), Goal, Result) :- !, answers(X, limit(N, test:Goal), Got), same(Want, Got, Result).
run(first(X, Want), Goal, Result) :- !,
    answers(X, once(test:Goal), Got), ( Got = [One] -> same(Want, One, Result) ; Result = [term("Expected: ", Want), text("Got:      no")] ).
run(error(E), Goal, Result) :-
    catch(( call(test:Goal) -> Got = yes ; Got = no ), Error, true),
    (   nonvar(Error), subsumes_term(E, Error) -> Result = []
    ;   nonvar(Error) -> throw(Error)
    ;   Result = [term("Expected an error: ", E), term("Got:               ", Got)] ).

answers(X, Goal, Xs) :- findall(Y, ( call(test:Goal), copy_term(X, Y, _) ), Xs).
same(Want, Got, Result) :- ( Want =@= Got -> Result = [] ; Result = [term("Expected: ", Want), term("Got:      ", Got)] ).
compare_answers(Want, Got, []) :- Want =@= Got, !.
compare_answers(Want, Got, Result) :-
    foldl(without, Got, Want, Missing), foldl(without, Want, Got, Extra),
    ( Missing == [] -> R1 = [] ; R1 = [term("Missing:      ", Missing)] ),
    ( Extra == [] -> R2 = [] ; R2 = [term("Not expected: ", Extra)] ),
    append([R1, R2, [term("All answers:  ", Got)]], Result).
without(X, Xs, Ys) :- ( select(Y, Xs, Ys0), Y =@= X -> Ys = Ys0 ; Ys = Xs ).

explain(time_limit_exceeded, [format("Still running after ~d seconds, so it may never end.", [S])]) :- !, seconds(S).
explain(blank_left(File, Line), [text(Text)]) :- !, blank_text(File, Line, Text).
explain(error(resource_error(_), _), [text("Ran out of memory. That usually means endless recursion.")]) :- !.
explain(error(existence_error(procedure, PI0), _), [format("~q isn't defined.", [PI])]) :- !, strip_module(PI0, _, PI1), shown(PI1, PI).
explain(Error, [message(Error)]).

% ---------------------------------------------------------------- printing

show(Names, Goal, Expected) :-
    ( Expected = work(N, _) -> format(atom(Note), "     (in at most ~D steps of work)", [N]) ; Note = '' ),
    \+ \+ ( maplist(name_hole, Names), write_goal(Goal, Text), format("          ?- ~w.~w~n", [Text, Note]) ).
name_hole(Name=Var) :- ( var(Var) -> Var = '$VAR'(Name) ; true ).
write_goal(Goal, Text) :- text(Goal, Text).
line(text(T)) :- format("          ~w~n", [T]).
line(format(F, Args)) :- format(atom(T), F, Args), line(text(T)).
line(term(Label, T)) :- text(T, X), format("          ~w~w~n", [Label, X]).
line(answer(_)).
line(message(E)) :- message_to_codes_(E, T), format("          ~w~n", [T]).
message_to_codes_(E, Text) :-
    with_output_to(string(T0), ( current_output(O), phrase(prolog:translate_message(E), Lines) -> print_message_lines(O, '', Lines) ; true )),
    split_string(T0, "\n", " ", Parts0), exclude(==(""), Parts0, Parts), atomic_list_concat(Parts, ' ', Text).
text(T, Short) :-
    copy_term(T, C, _), numbervars(C, 0, _, [singletons(true)]),
    format(atom(A), "~W", [C, [numbervars(true), quoted(true), portray(true), spacing(next_argument)]]),
    ( atom_length(A, L), L > 600 -> sub_atom(A, 0, 600, _, Start), atom_concat(Start, ' ...', Short) ; Short = A ).

% ---------------------------------------------------------------- ./check

check :-
    current_prolog_flag(argv, Args),
    catch(check(Args), error(E, C), ( E = io_error(write, _) -> halt(2) ; print_message(error, error(E, C)), halt(2) )).

check(Args) :-
    options(Args, Target),
    (   Target = _/_ -> check_one(Target)
    ;   ( integer(Target) ; Target == capstone ) -> check_aspect(Target)
    ;   Target = run(File) -> run(File)
    ;   usage, halt(2) ).

options([], none).
options(['--use-solutions'|As], T) :- !, options(As, T), ( T = _/_ -> before(T, E), assertz(setting(use_solutions(E))) ; assertz(setting(use_solutions(all))) ).
options(['--solution'|As], T) :- !, options(As, T), assertz(setting(use_solutions(all))), assertz(setting(flag('--solution'))).
options(['--file', F|As], T) :- !, options(As, T), absolute_file_name(F, Abs), assertz(setting(file(T, Abs))).
options(['--brief'|As], T) :- !, options(As, T), assertz(setting(brief)).
options(['--run', File], run(File)) :- !.
options([A], T) :- target(A, T), !.
options(_, _) :- usage, halt(2).
before(A/N, A/M) :- M is N-1.

% 01/04, 1/4, 01, capstone/3, capstone, or a path to an exercise's folder or to a file in it
target(Text, Target) :-
    split_string(Text, "/", "/", Parts0), exclude([P]>>memberchk(P, [".", "exercises", "", "starter.pl", "PROBLEM.md"]), Parts0, Parts),
    maplist(leading_number, Parts, Ns), ( Ns = [A] -> Target = A ; Ns = [A, N], Target = A/N ).
leading_number("capstone", capstone) :- !.
leading_number(Part, N) :- split_string(Part, "-", "", [Digits|_]), number_string(N, Digits).

usage :- format(user_error, "Usage:
  ./check 01/04                   test exercise 04 of aspect 01
  ./check 01                      test all of aspect 01 (summary only)
  ./check --use-solutions 02/10   use the reference solution of every earlier exercise
  ./check --solution 01/04        test the reference solution instead of yours
  ./ask 01/04                     load an exercise, and ask it questions
  ./check capstone/3              test milestone 3 of the capstone
  ./check --run capstone/protocols/ns.txt   look for attacks, with the finished capstone
You can also give an exercise's folder, so that tab completion works.~n", []).

testing(E) :- file(E, File0), absolute_file_name(File0, File), assertz(setting(testing(File))).

load(E) :-
    ( E = capstone/_ -> assertz(setting(milestone)) ; true ),
    folder(E, Folder), !, atom_concat(Folder, '/test.pl', Test), testing(E),
    style_check(-singleton), load_files(test:Test, [silent(true)]).
load(E) :- number_of(E, Text), format(user_error, "There is no exercise ~w. Try 01/04.~n", [Text]), halt(2).

check_one(E) :-
    load(E), E = A/N, folder(E, Folder), file_base_name(Folder, Name),
    ( load_error -> format("~nProlog couldn't read the file. Fix the first error above, and run this again.~n"), halt(2) ; true ),
    ( setting(brief) -> true ; aspect(A, A2), format("~n~w/~w~n~n", [A2, Name]) ),
    say_problems,
    findall(Id, clause(test:kit_question(Id, _, _, _, _), true), Ids),
    length(Ids, Total), foldl(check_question, Ids, 0, Passed),
    (   Passed =:= Total, Total > 0 ->
        format("~nAll ~d tests pass.", [Total]),
        atom_concat(Folder, '/.solutions/old-way.pl', Old),
        ( A \== capstone, N > 3, exists_file(Old) -> format(" Now read \"After it passes\" in PROBLEM.md.") ; true ), nl, halt(0)
    ;   format("~n~d of ~d tests pass.~n", [Passed, Total]), halt(1) ).

% These warnings wait until the file is loaded, so that rules with a blank don't cause any.
say_problems :-
    forall(once_only(File, Line, Names),
           ( file_directory_name(File, Folder), file_base_name(Folder, Exercise), file_base_name(File, Name), atomic_list_concat(Names, ', ', Text),
             format("Warning: ~w/~w, line ~d: only used once: ~w. Is it misspelled? If not, put _ in front.~n", [Exercise, Name, Line, Text]) )),
    ( once_only(_, _, _) -> nl ; true ),
    say_unwritten.

% The exercise's own predicates by name, and unfinished exercises that it imports by number
say_unwritten :-
    setting(testing(Own)),
    findall(Text, ( unwritten(M, PI0), module_property(M, file(Own)), shown(PI0, PI), format(atom(Text), "~w", [PI]) ), Texts),
    findall(Text, ( ( unwritten(M, _), module_property(M, file(F)) ; blank(_, F, _) ), F \== Own, numbers(F, Text) ), Others0), sort(Others0, Others),
    (   Others == [] -> true
    ;   listed(Others, Earlier),
        format("  This one builds on ~w. Finish that first, or add --use-solutions to borrow the~n  reference solution.~n~n", [Earlier]) ),
    ( Texts == [] -> true ; atomic_list_concat(Texts, ', ', All), format("  Not written yet: ~w~n~n", [All]) ).

listed([A], A) :- !.
listed([A, B], Text) :- !, format(atom(Text), "~w and ~w", [A, B]).
listed([A|As], Text) :- length(As, N), format(atom(Text), "~w and ~d other parts", [A, N]).

numbers(File, Text) :-
    split_string(File, "/", "", Parts), ( append(_, [Aspect, "exercises", Exercise|_], Parts) -> true ; append(_, [Aspect, Exercise|_], Parts), Aspect = "capstone" ),
    leading_number(Aspect, A), leading_number(Exercise, N), number_of(A/N, Text).

check_question(Id, Passed0, Passed) :-
    test:kit_question(Id, Label, Goal, Expected, Names), !,
    (   blank(directive, File, Line) -> blank_text(File, Line, Text), Result = [text(Text)]
    ;   copy_term(Goal-Expected, G-E), result(G, E, Result) ),
    (   Result == [] -> format("  pass  ~w~n", [Label]), Passed is Passed0+1
    ;   format("  FAIL  ~w~n", [Label]), show(Names, Goal, Expected), maplist(line, Result), Passed = Passed0,
        ( setting(brief) -> halt(1) ; true ) ),
    flush_output.

check_aspect(A) :-
    aspect(A, A2), ( folders(A, Folders) -> true ; format(user_error, "There is no aspect ~w. Try 01.~n", [A2]), halt(2) ),
    ( setting(use_solutions(_)) -> Extra0 = ['--use-solutions'] ; Extra0 = [] ), ( setting(flag(F)) -> Extra = [F] ; Extra = Extra0 ),
    foldl(check_folder(A, Extra), Folders, 0, Passed), length(Folders, Total),
    ( A == capstone -> What = milestones ; What = exercises ),
    format("~n~d of ~d ~w pass.~n", [Passed, Total, What]),
    ( Passed =:= Total -> halt(0) ; format("To see why one fails: ./check ~w/<number>~n", [A2]), halt(1) ).
check_folder(A, Extra, Folder, P0, P) :-
    file_base_name(Folder, Name), leading_number(Name, N), root(Root), atom_concat(Root, '/check', Check),
    format(atom(Target), "~w/~d", [A, N]), append(['--brief'|Extra], [Target], Args),
    process_create(Check, Args, [stdout(null), stderr(null), process(Pid)]), process_wait(Pid, Status),
    ( Status == exit(0) -> P is P0+1, Word = pass ; P = P0, Word = 'FAIL' ), format("  ~w  ~w~n", [Word, Name]), flush_output.
aspect(A, Text) :- ( A == capstone -> Text = A ; two_digits(A, Text) ).

% The capstone's own main program. It uses the student's milestones, or the reference with --use-solutions.
run(File) :-
    ( exists_file(File) -> true ; format(user_error, "There is no file ~w.~n", [File]), halt(2) ),
    assertz(setting(testing(File))),
    load_files(user:exercise(capstone/main), []),
    ( load_error -> halt(2) ; true ), say_problems,
    ( unwritten(_, _) -> halt(2) ; true ),
    ( user:main(File) -> halt(0) ; halt(1) ).

% ---------------------------------------------------------------- ./ask

% With a milestone come the earlier ones, the given files, and `why` from 07/05.
load_milestones(Last) :-
    forall(member(E, [capstone/examples, capstone/plays, 07/05]), load_files(user:exercise(E), [])),
    forall(between(1, Last, N), load_files(user:exercise(capstone/N), [])),
    set_prolog_flag(answer_write_options, [quoted(true), portray(true), max_depth(0), spacing(next_argument)]).

ask :-
    current_prolog_flag(argv, Args), options(Args, E),
    ( E = _/_ -> true ; usage, halt(2) ),
    ( file(E, File) -> testing(E) ; load(E) ),
    set_prolog_flag(toplevel_prompt, '?- '),
    ( E = capstone/Last -> load_milestones(Last) ; load_files(user:File, []) ),
    folder(E, Folder), atom_concat(Folder, '/programs.pl', Programs), ( exists_file(Programs) -> load_files(user:Programs, []) ; true ),
    say_problems, assertz(setting(live)), number_of(E, Text),
    forall(( blank(_, File, Line), setting(testing(File)) ), ( blank_text(File, Line, Blank), format("~w~n", [Blank]) )),
    format("Loaded ~w. End each question with a dot, and press ; to see the next answer.~nType make. to load your changes, and halt. to leave.~n~n", [Text]).
