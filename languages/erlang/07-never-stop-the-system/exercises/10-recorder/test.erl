-module(test).
-export([questions/0]).
-import(recorder, [start/1, story/1, shortest/2]).
-import(lab, [calm/0]).

questions() -> [
    {"Three messages, and then it's asked for the story",
     fun() ->
         Machine = machine(),
         Recorder = start(Machine),
         send(Machine, [brew, fill, brew]),
         story(Recorder)
     end, [brew, fill, brew]},
    {"Nothing has happened yet", fun() -> story(start(machine())) end, []},
    {"It's asked twice, and something happens in between",
     fun() ->
         Machine = machine(),
         Recorder = start(Machine),
         send(Machine, [brew]),
         First = story(Recorder),
         send(Machine, [fill]),
         {First, story(Recorder)}
     end, {[brew], [brew, fill]}},
    {"The machine has crashed. What's the story?",
     fun() -> {Recorder, badarith} = crash([brew, take_tank, brew]), story(Recorder) end,
     [brew, take_tank, brew]},
    {"Whoever started the recorder has ended",
     fun() ->
         Machine = machine(),
         Me = self(),
         {Pid, Ref} = spawn_monitor(fun() -> Me ! {recorder, start(Machine)} end),
         Recorder = receive {recorder, R} -> R end,
         receive {'DOWN', Ref, process, Pid, normal} -> ok end,
         calm(),
         send(Machine, [brew, fill]),
         story(Recorder)
     end, [brew, fill]},
    {"The one who started it goes on, and tidies up its memory",
     fun() ->
         Machine = machine(),
         Recorder = start(Machine),
         erlang:garbage_collect(),
         calm(),
         send(Machine, [brew, fill]),
         story(Recorder)
     end, [brew, fill]},
    {"Does the machine hear anything that's meant for the recorder?",
     fun() ->
         Me = self(),
         Machine = spawn(fun() -> Me ! {heard, everything_until(the_end)} end),
         Recorder = start(Machine),
         send(Machine, [brew]),
         story(Recorder),
         send(Machine, [fill, the_end]),
         receive {heard, Messages} -> Messages end
     end, [brew, fill, the_end]},
    {"After a busy day with 200 messages, it crashes. Which ones matter?",
     fun() -> {Recorder, badarith} = crash(a_busy_day()), shortest(Recorder, coffee_machine()) end,
     [take_tank, brew]},
    {"Another crash, for which it takes five messages",
     fun() ->
         Day = [{badge, 3}, brew, {badge, 4}, brew, fill, {badge, 5}, brew, {badge, 3}, {badge, 9}, brew],
         {Recorder, box_is_full} = crash(Day),
         shortest(Recorder, coffee_machine())
     end, [brew, brew, fill, brew, brew]},
    {"Somebody pulled the plug. The messages had nothing to do with it",
     fun() ->
         Machine = machine(),
         Recorder = start(Machine),
         send(Machine, [brew, fill, brew]),
         exit(Machine, kill),
         calm(),
         shortest(Recorder, coffee_machine())
     end, no}
].

%% ---------------------------------------------------------------- the coffee machine

coffee_machine() -> {#{water => 3, box => 0}, fun coffee/2}.

%% The box takes what's left of three cups.
coffee({badge, _}, State) -> {hello, State};
coffee(fill, State) -> {ok, State#{water := 3}};
coffee(take_tank, State) -> {ok, State#{water := no_tank}};
coffee(empty_box, State) -> {ok, State#{box := 0}};
coffee(brew, #{water := 0} = State) -> {no_water, State};
coffee(brew, #{water := Water, box := Box} = State) ->
    Left = Water - 1,
    Box < 3 orelse error(box_is_full),
    {coffee, State#{water := Left, box := Box + 1}}.

machine() -> spawn(fun() -> hears(coffee_machine()) end).
hears({State, Handle}) ->
    receive
        Message -> {_Answer, NewState} = Handle(Message, State), hears({NewState, Handle})
    end.

%% Everybody has a badge. After every second cup, somebody empties the box and fills the tank. At the end,
%% they take the tank out, and a lot of people come by before the next cup.
a_busy_day() ->
    Cup = fun(N) -> [{badge, N}, brew, {badge, N + 1}, brew, empty_box, fill] end,
    Before = lists:append([Cup(N) || N <- lists:seq(1, 30)]),
    Before ++ [take_tank] ++ [{badge, N} || N <- lists:seq(1, 18)] ++ [brew].

send(Pid, Messages) -> [Pid ! Message || Message <- Messages], ok.

%% Starts a machine with a recorder, and sends it these messages, until it crashes: {Recorder, Reason}.
crash(Messages) ->
    Machine = machine(),
    Recorder = start(Machine),
    Ref = monitor(process, Machine),
    send(Machine, Messages),
    receive {'DOWN', Ref, process, Machine, {Reason, _Stack}} -> {Recorder, Reason} end.

everything_until(Last) -> receive Last -> [Last]; Message -> [Message | everything_until(Last)] end.
