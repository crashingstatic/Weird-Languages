-module(test).
-export([questions/0]).
-import(poison_job, [run/3]).

questions() -> [
    {"Five files, and one has a virus",
     fun() -> run(fun scan/1, [cat, dog, virus, cat, dog], patient()) end,
     {[clean, clean, virus, clean, clean], []}},
    {"No files at all", fun() -> run(fun scan/1, [], patient()) end, {[], []}},
    {"Which of these goes to a human?",
     fun() -> sent_to_a_human(run(fun scan/1, [cat, dog, crash, cat, dog, cat, dog], patient())) end,
     [crash]},
    {"What about the others? One of them has a virus",
     fun() -> {Verdicts, _} = run(fun scan/1, [cat, dog, crash, virus, cat], patient()), Verdicts end,
     [clean, clean, virus, clean]},
    {"Five bad files, each in its own way, and the first one twice",
     fun() ->
         sent_to_a_human(run(fun scan/1, [kill, cat, kill, hang, dog, eats_memory, cat, crash], impatient()))
     end, [kill, kill, hang, eats_memory, crash]},
    {"Why was the scanner stopped?",
     fun() -> {_, DeadLetters} = run(fun scan/1, [cat, hang, dog], impatient()), DeadLetters end,
     [{hang, too_long}]},
    {"And here?",
     fun() -> {_, DeadLetters} = run(fun scan/1, [cat, dog, eats_memory], patient()), DeadLetters end,
     [{eats_memory, too_big}]},
    {"The scanner has a bad day, and crashes the first time that it gets the dog alone",
     fun() ->
         {Verdicts, DeadLetters} = run(crashes_once_with([dog]), [dog, crash], patient()),
         {Verdicts, sent_to_a_human({Verdicts, DeadLetters})}
     end, {[clean], [crash]}},
    {"100 good files. Who goes to a human, with a single start?",
     fun() -> sent_to_a_human(with_at_most(1, lists:duplicate(100, cat))) end, []},
    {"1000 files, and three are bad. Who goes to a human, with at most 200 starts?",
     fun() ->
         {Cats, Dogs} = {lists:duplicate(300, cat), lists:duplicate(697, dog)},
         sent_to_a_human(with_at_most(200, Cats ++ [crash] ++ Dogs ++ [kill, crash]))
     end, [crash, kill, crash]},
    {"1000 good files that are too much for the memory together. How many verdicts are there?",
     fun() ->
         {Verdicts, DeadLetters} = run(fun needs_memory/1, lists:duplicate(1000, cat), patient()),
         {length(Verdicts), DeadLetters}
     end, {1000, []}}
].

patient() -> #{time => 3000, memory => 20_000_000}.
impatient() -> #{time => 200, memory => 20_000_000}.

sent_to_a_human({started_more_often_than, _} = TooOften) -> TooOften;
sent_to_a_human({_, DeadLetters}) -> [File || {File, _} <- DeadLetters].

%% The scanner. It has to survive all files to say anything.
scan(Files) -> [verdict(File) || File <- Files].
verdict(virus) -> virus;
verdict(crash) -> error(what_is_this);
verdict(kill) -> exit(self(), kill);
verdict(hang) -> receive never -> clean end;
verdict(eats_memory) -> more_and_more([]);
verdict(_) -> clean.
more_and_more(List) -> more_and_more([List | lists:seq(1, 1000) ++ List]).

%% Needs about 160 kilobytes for each file, until it's done with all of them.
needs_memory(Files) ->
    Opened = [lists:seq(1, 10_000) || _ <- Files],
    [clean || [1 | _] <- Opened].

crashes_once_with(Files) ->
    Times = counters:new(1, []),
    fun(Now) ->
        Now =:= Files andalso counters:add(Times, 1, 1),
        {Now, counters:get(Times, 1)} =:= {Files, 1} andalso error(just_bad_luck),
        scan(Now)
    end.

%% Runs it, unless it starts the scanner more often than that.
with_at_most(MaxStarts, Files) ->
    Me = self(),
    Starts = counters:new(1, []),
    Scan = fun(Now) ->
        counters:add(Starts, 1, 1),
        counters:get(Starts, 1) > MaxStarts andalso begin Me ! too_often, receive never -> ok end end,
        scan(Now)
    end,
    Pid = spawn_link(fun() -> Me ! {result, run(Scan, Files, patient())} end),
    receive
        {result, Result} -> Result;
        too_often -> unlink(Pid), exit(Pid, kill), {started_more_often_than, MaxStarts}
    end.
