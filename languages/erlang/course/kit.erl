-module(kit).
%% The tools behind ./check and ./ask. You don't need to read this to do the course.
-export([check/0, ask/0, reload/0]).

-define(SECONDS, 5).                  % for each question
-define(WORDS, 32 * 1024 * 1024).     % 256 MB for each process

%% ---------------------------------------------------------------- the command line

check() -> run(fun() ->
    case options(init:get_plain_arguments()) of
        #{target := {_, _}} = O -> check_one(O);
        #{target := Aspect} = O -> check_aspect(Aspect, O)
    end end).

%% Stop quietly if nobody reads the output any more, as in ./check 01 | head -3
run(Main) ->
    ok = io:setopts([{encoding, unicode}]),
    Status = try Main() catch throw:{stop, Text} -> say("~ts~n", [Text]), 2; error:terminated -> 2 end,
    halt(Status).

say(Format, Args) -> io:format(Format, Args).
stop(Format, Args) -> throw({stop, io_lib:format(Format, Args)}).

options(["--use-solutions" | As]) ->
    case options(As) of #{solutions := all} = O -> O; O -> O#{solutions => earlier} end;
options(["--solution" | As]) -> (options(As))#{solutions => all};
options(["--brief" | As]) -> (options(As))#{brief => true};
options(["--file", File | As]) -> (options(As))#{file => File};
options([Target]) -> maps:merge(#{solutions => none, brief => false}, #{target => target(Target)});
options(_) -> stop("~ts", [usage()]).

%% 01/04, 1/4, 01, or a path to an exercise's folder or to a file in it
target(Text) ->
    Parts = string:lexemes(Text, "/") -- [".", "exercises", "starter.erl", "PROBLEM.md"],
    case [string:to_integer(P) || P <- Parts] of
        [{A, _}] when is_integer(A) -> A;
        [{A, _}, {N, _}] when is_integer(A), is_integer(N) -> {A, N};
        _ -> stop("~ts", [usage()])
    end.

usage() ->
    "Usage:\n"
    "  ./check 01/04                   test exercise 04 of aspect 01\n"
    "  ./check 01                      test all of aspect 01 (summary only)\n"
    "  ./check --use-solutions 02/10   use the reference solution of every earlier exercise\n"
    "  ./check --solution 01/04        test the reference solution instead of yours\n"
    "  ./ask 01/04                     load an exercise, and try it out\n"
    "You can also give an exercise's folder, so that tab completion works.".

number({A, N}) -> io_lib:format("~2..0b/~2..0b", [A, N]).

%% ---------------------------------------------------------------- finding files

%% All exercises: #{{1, 4} => ".../01-say-what-you-expect/exercises/04-nobody-planned-for-this"}
exercises() ->
    Found = filelib:wildcard(os:getenv("COURSE") ++ "/[0-9][0-9]-*/exercises/[0-9][0-9]-*"),
    #{{two_digits(filename:dirname(filename:dirname(F))), two_digits(F)} => F || F <- Found}.
two_digits(Path) -> list_to_integer(lists:sublist(filename:basename(Path), 2)).

folder(E) ->
    case exercises() of
        #{E := Folder} -> Folder;
        _ -> stop("There is no exercise ~ts. Try 01/04.", [number(E)])
    end.

%% An exercise's module has its folder's name: nobody_planned_for_this
module_of(Folder) -> list_to_atom(lists:nthtail(3, [case C of $- -> $_; _ -> C end || C <- filename:basename(Folder)])).

file(E, #{target := E, file := File}) -> File;
file(E, #{solutions := all}) -> folder(E) ++ "/.solutions/solution.erl";
file(E, #{solutions := earlier, target := T}) when E < T -> folder(E) ++ "/.solutions/solution.erl";
file(E, _) -> folder(E) ++ "/starter.erl".

%% ---------------------------------------------------------------- loading

%% Compiles and loads an exercise, and the earlier ones that it uses, or that its test uses. The answer
%% says what's unfinished: #{{1, 4} => {[Line with a blank], [{Name, Arity} that isn't written]}}
load(E, TestForms, O) -> load_all([E | used(E, TestForms)], O, #{}).
load_all([], _, Done) -> Done;
load_all([E | Es], O, Done) when is_map_key(E, Done) -> load_all(Es, O, Done);
load_all([E | Es], O, Done) ->
    {Forms, Blanks, Unwritten} = read(file(E, O)),
    Own = module_of(folder(E)),
    compile(file(E, O), Own, Forms, E =:= maps:get(target, O) andalso Blanks =:= [] andalso Unwritten =:= []),
    load_all(used(E, Forms) ++ Es, O, Done#{E => {Blanks, Unwritten}}).

%% ?___ is a macro that nobody defines, so to plain Erlang, a blank is an error. Here it's an atom,
%% and a clause with a blank in it becomes one that says so when it's reached.
-define(BLANK, '?___').

read(File) ->
    Options = [{source_name, filename:basename(File)}, {location, {1, 1}}, {macros, [{'___', ?BLANK}]}],
    Forms0 = case epp:parse_file(File, Options) of {ok, Fs} -> Fs; {error, Why} -> stop("~ts: ~ts", [File, file:format_error(Why)]) end,
    case [Problem || {error, Problem} <- Forms0] of
        [] -> ok;
        Problems -> show_problems(File, "", Problems), cant_read()
    end,
    Module = hd([M || {attribute, _, module, M} <- Forms0] ++ [none]),
    Blanks = [blank(C) || {function, _, _, _, Cs} <- Forms0, C <- Cs, blank(C) =/= none],
    Written = [{F, A} || {function, _, F, A, _} <- Forms0],
    Unwritten = lists:append([FAs -- Written || {attribute, _, export, FAs} <- Forms0]),
    {[without_blanks(F, Module, Unwritten) || F <- Forms0], Blanks, Unwritten}.

without_blanks({function, L, F, A, Cs}, Module, _) -> {function, L, F, A, until_blank(Cs, A, Module)};
without_blanks({attribute, L, export, FAs}, _, Unwritten) -> {attribute, L, export, FAs -- Unwritten};
without_blanks(Form, _, _) -> Form.

until_blank([], _, _) -> [];
until_blank([C | Cs], A, Module) ->
    case blank(C) of
        none -> [C | until_blank(Cs, A, Module)];
        Line ->
            L = element(2, C),
            Stop = {remote, L, {atom, L, erlang}, {atom, L, error}},
            [{clause, L, lists:duplicate(A, {var, L, '_'}), [], [{call, L, Stop, [erl_parse:abstract({blank_left, Module, Line}, L)]}]}]
    end.

%% The line of the first blank in a form, or none.
blank({atom, L, ?BLANK}) -> erl_anno:line(L);
blank(T) when is_tuple(T) -> blank(tuple_to_list(T));
blank([X | Xs]) -> case blank(X) of none -> blank(Xs); Line -> Line end;
blank(_) -> none.

%% The earlier exercises that a file uses, which means that it calls or imports their functions
used(E, Forms) -> Modules = lists:usort(modules(Forms)), [X || X := F <- exercises(), X < E, lists:member(module_of(F), Modules)].
modules({remote, _, {atom, _, M}, F}) -> [M | modules(F)];
modules({attribute, _, import, {M, _}}) -> [M];
modules({'fun', _, {function, {atom, _, M}, _, _}}) -> [M];
modules(T) when is_tuple(T) -> modules(tuple_to_list(T));
modules([X | Xs]) -> modules(X) ++ modules(Xs);
modules(_) -> [].

compile(File, Module, Forms, Warn) -> compile(File, Module, Forms, Warn, []).
compile(File, Module, Forms, Warn, More) ->
    case compile:forms(Forms, [binary, return, {source, File} | More]) of
        {ok, Module, Code, Ws} ->
            [show_problems(File, "Warning: ", Problems) || Warn, {_, Problems} <- Ws],
            {module, Module} = code:load_binary(Module, File, Code),
            persistent_term:put(course_modules, [{Module, File, Code} | lists:keydelete(Module, 1, persistent_term:get(course_modules, []))]);
        {ok, Other, _, _} ->
            stop("~ts: the first line must be -module(~ts). It says ~ts.", [File, Module, Other]);
        {error, Es, _} ->
            [show_problems(File, "", Problems) || {_, Problems} <- Es], cant_read()
    end.

%% The test's own functions are exported, so that they work in ./ask
load_test(Test, Forms) ->
    Lab = os:getenv("COURSE") ++ "/course/lab.erl",
    {LabForms, _, _} = read(Lab), compile(Lab, lab, LabForms, false),
    compile(Test, test, Forms, false, [export_all, nowarn_export_all]).

cant_read() -> stop("Erlang couldn't compile the file. Fix the first error above, and run this again.", []).

%% With the line, and a mark under the place
show_problems(File, Prefix, Problems) ->
    {ok, Text} = file:read_file(File),
    Lines = string:split(unicode:characters_to_list(Text), "\n", all),
    [case Problem of
         {{L, C}, M, D} ->
             say("~ts~ts, line ~b: ~ts~n", [Prefix, filename:basename(File), L, M:format_error(D)]),
             L =< length(Lines) andalso string:trim(lists:nth(L, Lines)) =/= "" andalso say("    ~ts~n    ~ts^~n~n", [lists:nth(L, Lines), lists:duplicate(C - 1, $\s)]);
         {_, M, D} -> say("~ts~ts: ~ts~n~n", [Prefix, filename:basename(File), M:format_error(D)])
     end || Problem <- Problems].

%% ---------------------------------------------------------------- testing one exercise

check_one(#{target := E, brief := Brief} = O) ->
    Folder = folder(E), Test = Folder ++ "/test.erl",
    Brief orelse say("~n~ts/~ts~n~n", [string:slice(number(E), 0, 2), filename:basename(Folder)]),
    {Forms, _, _} = read(Test),
    Unfinished = load(E, Forms, O),
    load_test(Test, Forms),
    say_unfinished(E, Unfinished),
    erlang:system_flag(max_heap_size, #{size => ?WORDS, kill => true, error_logger => false, include_shared_binaries => true}),
    logger:set_primary_config(level, none),
    Questions = lists:zip(test:questions(), sources(Test)),
    Passed = ask_all(Questions, E, Brief, 0),
    case length(Questions) of
        Passed -> say("~nAll ~b tests pass.~n", [Passed]), Brief orelse afterward(Folder), 0;
        Total -> Brief orelse say("~n~b of ~b tests pass.~n", [Passed, Total]), 1
    end.

afterward(Folder) ->
    case file:read_file(Folder ++ "/.solutions/after.md") of {ok, Text} -> say("~n~ts", [Text]); _ -> ok end,
    filelib:is_file(Folder ++ "/.solutions/old-way.erl") andalso
        say("~nThe familiar way, which fails some of these tests: .solutions/old-way.erl~n", []).

say_unfinished(E, Unfinished) ->
    Earlier = [number(X) || X := U <- maps:iterator(Unfinished, ordered), X =/= E, U =/= {[], []}],
    Earlier =:= [] orelse say("  This one builds on ~ts. Finish that first, or add --use-solutions to borrow~n  the reference solution.~n~n", [lists:join(" and ", Earlier)]),
    #{E := {_, Unwritten}} = Unfinished,
    Unwritten =:= [] orelse say("  Not written yet: ~ts~n~n", [lists:join(", ", [name(U) || U <- Unwritten])]).
name({F, A}) -> io_lib:format("~tw/~b", [F, A]).

ask_all([], _, _, Passed) -> Passed;
ask_all([{{Label, Question, Expected}, Source} | Qs], E, Brief, Passed) ->
    {Result, Crash} = answer(Question),
    case is_right(Expected, Result) of
        true -> say("  pass  ~ts~n", [Label]), ask_all(Qs, E, Brief, Passed + 1);
        false ->
            say("  FAIL  ~ts~n", [Label]),
            say("~ts.~n", [indent("> ", Source)]),
            [say("          ~ts~n", [L]) || L <- why(Result, E, ["Expected: " ++ wanted(Expected)]) ++ meanwhile(Crash)],
            case Brief of true -> Passed; false -> ask_all(Qs, E, Brief, Passed) end
    end.

%% Each question runs in a process of its own. Afterward, that process and all that it has started
%% are killed. The answer comes with the first crash among those, because nobody else reports it.
answer(Question) ->
    Session = trace:session_create(kit, self(), []),
    {Pid, Ref} = spawn_monitor(fun() -> receive go -> exit({kit, attempt(Question)}) end end),
    trace:process(Session, Pid, true, [procs, set_on_spawn]),
    persistent_term:put(course_kit, self()),
    Pid ! go,
    Result = result(Ref, ?SECONDS),
    demonitor(Ref, [flush]),
    {Children, Crashes} = news(Session),
    kill_all(Session, [Pid | Children]),
    trace:session_destroy(Session),
    {Result, lists:sublist(Crashes, 1)}.

result(Ref, Seconds) ->
    receive
        {'DOWN', Ref, _, _, {kit, Result}} -> Result;
        {'DOWN', Ref, _, _, Why} -> {died, Why};
        {trace, _, exit, {{blank_left, _, _} = Blank, Stack}} -> {crash, error, Blank, Stack};
        machines_start -> result(Ref, 60);
        machines_ready -> result(Ref, ?SECONDS)
    after Seconds * 1000 -> too_long end.

attempt(Question) -> try {value, Question()} catch Class:Why:Stack -> {crash, Class, Why, Stack} end.

kill_all(_, []) -> ok;
kill_all(Session, Pids) ->
    [begin R = monitor(process, P), exit(P, kill), receive {'DOWN', R, _, _, _} -> ok end end || P <- Pids],
    {Children, _} = news(Session),
    kill_all(Session, Children).

%% What the trace says: {[Pid that was started], [{Reason, Stack} of a crash]}
news(Session) ->
    Ref = trace:delivered(Session, all), receive {trace_delivered, all, Ref} -> ok end,
    news([], []).
news(Pids, Crashes) ->
    receive
        {trace, _, spawn, P, _} -> news([P | Pids], Crashes);
        {trace, _, exit, {_, [{_, _, _, _} | _]} = Crash} -> news(Pids, [Crash | Crashes]);
        T when element(1, T) =:= trace -> news(Pids, Crashes)
    after 0 -> {Pids, lists:reverse(Crashes)} end.

%% What a question may expect: a value, or a crash, or {crash, Term} for one that mentions a term.
is_right(_, {crash, error, {blank_left, _, _}, _}) -> false;
is_right(_, {crash, error, undef, _}) -> false;
is_right(crash, {crash, _, _, _}) -> true;
is_right({crash, Term}, {crash, _, Why, Stack}) -> mentions(Term, [Why, Stack]);
is_right(Value, {value, Value}) -> true;
is_right(_, _) -> false.

mentions(T, T) -> true;
mentions(T, [X | Xs]) -> mentions(T, X) orelse mentions(T, Xs);
mentions(T, X) when is_tuple(X) -> mentions(T, tuple_to_list(X));
mentions(T, X) when is_map(X) -> mentions(T, maps:to_list(X));
mentions(_, _) -> false.

%% ---------------------------------------------------------------- what the student sees

why({crash, error, {blank_left, M, Line}, _}, E, _) -> [io_lib:format("There's still a blank (?___)~ts, on line ~b.", [elsewhere(M, E), Line])];
why({crash, error, undef, [{M, F, Args, _} | _]}, E, _) ->
    A = if is_list(Args) -> length(Args); true -> Args end,
    case lists:member(M, [module_of(F1) || _ := F1 <- exercises()]) of
        true -> [io_lib:format("~ts~ts isn't written yet.", [name({F, A}), elsewhere(M, E)])];
        false -> [io_lib:format("There's no function ~tw:~ts.", [M, name({F, A})])]
    end;
why(too_long, _, _) -> [io_lib:format("Still running after ~b seconds, so it may never end.", [?SECONDS])];
why({died, killed}, _, _) -> ["It needed more than 256 MB of memory. That usually means endless recursion."];
why({died, Why}, _, Want) -> Want ++ ["Got:      the process ended, and said " ++ short(Why)];
why({value, V}, _, Want) -> Want ++ ["Got:      " ++ short(V)];
why({crash, Class, Why, Stack}, _, Want) ->
    [First | More] = exception(Class, Why, Stack),
    Want ++ ["Got:      " ++ First | ["          " ++ L || L <- More]].

meanwhile([{Why, Stack}]) -> ["Meanwhile, a process that this started has crashed:" | ["  " ++ L || L <- exception(error, Why, Stack)]];
meanwhile([]) -> [].

exception(Class, Why, Stack) ->
    Trim = fun(M, _, _) -> M =:= ?MODULE orelse M =:= test end,
    Text = erl_error:format_exception(Class, Why, Stack, #{stack_trim_fun => Trim, format_fun => fun(T, I) -> cut(io_lib:format("~*.tkP", [I, T, 80]), 400) end}),
    string:split(unicode:characters_to_list(Text), "\n", all).

elsewhere(M, E) -> case [X || X := F <- exercises(), module_of(F) =:= M, X =/= E] of [X] -> io_lib:format(" in ~ts", [number(X)]); [] -> "" end.

wanted(crash) -> "a crash";
wanted({crash, Term}) -> "a crash that shows " ++ short(Term);
wanted(Value) -> short(Value).

short(Term) -> cut(io_lib:format("~0tkP", [Term, 80]), 600).
cut(Text0, Max) -> Text = unicode:characters_to_list(Text0), case length(Text) > Max of true -> lists:sublist(Text, Max) ++ " ..."; false -> Text end.

%% The text of each question, as it's written in test.erl: what's between "fun() ->" and its "end".
sources(Test) ->
    {ok, Text} = file:read_file(Test),
    {ok, Tokens, _} = erl_scan:string(unicode:characters_to_list(Text), {1, 1}, [return, text]),
    funs(questions(Tokens)).

%% Only what's in questions(), and not the funs in helper functions
questions([{atom, _, questions}, {'(', _}, {')', _}, {white_space, _, _}, {'->', _} | Ts]) ->
    lists:takewhile(fun(T) -> element(1, T) =/= dot end, Ts);
questions([_ | Ts]) -> questions(Ts).

funs([{'fun', _}, {'(', _}, {')', _}, {white_space, _, _}, {'->', _} | Ts]) -> {Body, Rest} = to_end(Ts, 0, []), [Body | funs(Rest)];
funs([_ | Ts]) -> funs(Ts);
funs([]) -> [].
to_end([{'end', _} | Ts], 0, Acc) -> {lists:append(lists:reverse(Acc)), Ts};
to_end([T | Ts], Depth, Acc) ->
    Change = case {element(1, T), Ts} of
        {'end', _} -> -1;
        {'fun', [{'(', _} | _]} -> 1;
        {'fun', [{var, _, _}, {'(', _} | _]} -> 1;
        {W, _} when W =:= 'case'; W =:= 'if'; W =:= 'receive'; W =:= 'try'; W =:= 'begin'; W =:= 'maybe' -> 1;
        _ -> 0
    end,
    to_end(Ts, Depth + Change, [erl_anno:text(element(2, T)) | Acc]).

indent(Mark, Text) ->
    Lines = [string:trim(L, trailing) || L <- string:split(Text, "\n", all), string:trim(L) =/= ""],
    Margin = lists:min([1000 | [length(L) - length(string:trim(L, leading)) || L <- lists:nthtail(min(1, length(Lines)), Lines)]]),
    Cut = [string:trim(hd(Lines), leading) | [lists:nthtail(Margin, L) || L <- tl(Lines)]],
    lists:append(lists:join("\n", ["          " ++ case I of 1 -> Mark; _ -> "  " end ++ L || {I, L} <- lists:enumerate(Cut)])).

%% ---------------------------------------------------------------- testing an aspect

%% Each exercise gets its own Erlang, and as many run at once as there are cores.
check_aspect(A, O) ->
    Found = [{E, F} || {X, _} = E := F <- maps:iterator(exercises(), ordered), X =:= A],
    Found =:= [] andalso stop("There is no aspect ~2..0b. Try 01.", [A]),
    Flag = case O of #{solutions := none} -> []; #{solutions := all} -> ["--solution"]; _ -> ["--use-solutions"] end,
    Passed = check_folders(Found, Flag, 0),
    say("~n~b of ~b exercises pass.~n", [Passed, length(Found)]),
    case length(Found) of Passed -> 0; _ -> say("To see why one fails: ./check ~2..0b/<number>~n", [A]), 1 end.

check_folders([], _, Passed) -> Passed;
check_folders(Found, Flag, Passed) ->
    {Now, Later} = lists:split(min(erlang:system_info(schedulers_online), length(Found)), Found),
    Ports = [{F, open_port({spawn_executable, os:getenv("COURSE") ++ "/check"}, [{args, ["--brief"] ++ Flag ++ [number(E)]}, exit_status, stderr_to_stdout])} || {E, F} <- Now],
    Results = [begin S = status(P), say("  ~ts  ~ts~n", [case S of 0 -> "pass"; _ -> "FAIL" end, filename:basename(F)]), S end || {F, P} <- Ports],
    check_folders(Later, Flag, Passed + length([ok || 0 <- Results])).
status(Port) -> receive {Port, {exit_status, S}} -> S end.

%% ---------------------------------------------------------------- ./ask

ask() ->
    ok = io:setopts([{encoding, unicode}]),
    try options(init:get_plain_arguments()) of
        #{target := {_, _} = E} = O -> folder(E), persistent_term:put(kit, O), reload();
        _ -> say("~ts~n", [usage()]), halt(2)
    catch throw:{stop, Text} -> say("~ts~n", [Text]), halt(2) end.

%% Load the student's latest changes. The shell looks for a function without a module in the module
%% user_default, so that's where the exercise's functions go.
reload() ->
    #{target := E} = O = persistent_term:get(kit),
    try
        Test = folder(E) ++ "/test.erl", {Forms, _, _} = read(Test),
        Unfinished = load(E, Forms, O), load_test(Test, Forms),
        M = module_of(folder(E)), Functions = functions(M),
        shortcuts([{M, Functions}, {test, functions(test) -- [{questions, 0}]}, {lab, functions(lab)}]),
        say("~nLoaded ~ts~ts~n", [number(E), [[sep(I), name(FA)] || {I, FA} <- lists:enumerate(Functions)]]),
        say_unfinished(E, Unfinished),
        say("End each line with a dot. Type reload(). to load your changes, and q(). to leave.~nYou can also type the tests' questions, just as ./check shows them.~n", [])
    catch throw:{stop, Text} -> shortcuts([]), say("~ts~nThen type reload().~n", [Text]) end.

sep(1) -> ": ";
sep(_) -> ", ".

functions(M) -> [FA || {F, _} = FA <- M:module_info(exports), F =/= module_info].

%% If two modules have a function of the same name, the first one counts.
shortcuts(Modules) ->
    Names = maps:from_list(lists:reverse([{FA, M} || {M, FAs} <- Modules, FA <- FAs])),
    Call = fun(To, F, A) -> Vars = [{var, 1, list_to_atom("X" ++ integer_to_list(I))} || I <- lists:seq(1, A)],
        {function, 1, F, A, [{clause, 1, Vars, [], [{call, 1, {remote, 1, {atom, 1, To}, {atom, 1, F}}, Vars}]}]} end,
    {ok, _, Code} = compile:forms([{attribute, 1, module, user_default}, {attribute, 1, export, [{reload, 0} | maps:keys(Names)]}, Call(?MODULE, reload, 0) | [Call(M, F, A) || {F, A} := M <- Names]]),
    {module, _} = code:load_binary(user_default, "user_default", Code), ok.
