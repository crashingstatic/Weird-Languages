-module(test).
-export([questions/0]).
-import(say_no_early, [start/3, ask/2]).

questions() -> [
    {"One question per second, for 20 seconds. How many are helped in time?",
     fun() -> helped(1, 20, a_day([{20, 1}])) end, 20},
    {"Six questions in the first second. How many are helped in time?",
     fun() -> helped(1, 1, a_day([{1, 6}])) end, 6},
    {"A rush: two per second, for 100 seconds. How many of the 200 are helped in time?",
     fun() -> Calls = a_day([{100, 2}, {100, 1}]), at_least(90, helped(1, 100, Calls)) end, at_least_90},
    {"The rush is over, and there's one per second again. How many of the next 100 are helped in time?",
     fun() -> Calls = a_day([{100, 2}, {100, 1}]), at_least(95, helped(101, 200, Calls)) end, at_least_95},
    {"How many heard that it's busy, and only after more than 11 seconds?",
     fun() ->
         Calls = a_day([{100, 2}, {100, 1}]),
         length([late || {Asked, Told, busy} <- Calls, Told - Asked > 11])
     end, 0}
].

at_least(Want, N) when N >= Want -> list_to_atom("at_least_" ++ integer_to_list(Want));
at_least(_, N) -> N.

%% How many of those who asked between these seconds got an answer in at most ten seconds?
helped(From, To, Calls) ->
    length([yes || {Asked, Told, {ok, _}} <- Calls, Asked >= From, Asked =< To, Told - Asked =< 10]).

%% ---------------------------------------------------------------- a day at the help desk

%% a_day([{Seconds, N}]): for so many seconds, N people ask something in each second. Returns what happened to
%% each of them: {Second when they asked, Second when they were told, What they were told}.
%% Time only passes when everybody has done what they can do.
a_day(Plan) ->
    Clock = clock:start(),
    Me = self(),
    Work = fun(Question) ->
        Me ! {working_on, self()},
        receive that_took_a_second -> Question end
    end,
    Desk = start(Clock, Work, 10000),
    Seconds = lists:append([lists:duplicate(HowMany, N) || {HowMany, N} <- Plan]),
    seconds(1, Seconds, Clock, Desk, nobody, [], []).

seconds(_, [], _, _, nobody, [], Calls) -> lists:sort(Calls);
seconds(Now, Plan, Clock, Desk, Worker, Waiting, Calls) ->
    {N, Later} = case Plan of [First | Rest] -> {First, Rest}; [] -> {0, []} end,
    New = [customer(Desk, {Now, I}) || I <- lists:seq(1, N)],
    {Told1, Waiting1, Worker1} = settle(Worker, Waiting ++ New),
    clock:pass(Clock, 1000),
    is_pid(Worker1) andalso (Worker1 ! that_took_a_second),
    {Told2, Waiting2, Worker2} = settle(nobody, Waiting1),
    AtOnce = [{Asked, Now, Answer} || {Asked, Answer} <- Told1],
    AfterThat = [{Asked, Now + 1, Answer} || {Asked, Answer} <- Told2],
    seconds(Now + 1, Later, Clock, Desk, Worker2, Waiting2, AtOnce ++ AfterThat ++ Calls).

%% Somebody who asks. We know that the question is on its way when they wait for the answer.
customer(Desk, {Now, _} = Question) ->
    {Pid, Ref} = spawn_monitor(fun() -> exit({told, ask(Desk, Question)}) end),
    soon(fun() -> lists:member(process_info(Pid, status), [{status, waiting}, undefined]) end),
    {Now, Pid, Ref}.

%% Waits until the desk works on something, or nobody is waiting any more. Who has been told something by
%% then, and who hasn't?
settle(nobody, Waiting) ->
    receive
        {working_on, Worker} -> settle(Worker, Waiting)
    after 0 ->
        case lists:any(fun still_waits/1, Waiting) of
            true -> erlang:yield(), settle(nobody, Waiting);
            false -> told(nobody, Waiting)
        end
    end;
settle(Worker, Waiting) ->
    soon(fun() -> lists:all(fun at_rest/1, Waiting) end),
    told(Worker, Waiting).

told(Worker, Waiting) ->
    {Here, Gone} = lists:partition(fun still_waits/1, Waiting),
    Answer = fun(Ref) -> receive {'DOWN', Ref, process, _, {told, What}} -> What end end,
    {[{Asked, Answer(Ref)} || {Asked, _, Ref} <- Gone], Here, Worker}.

still_waits({_, Pid, _}) -> is_process_alive(Pid).

%% This customer has been told something, or has nothing to read.
at_rest({_, Pid, _}) ->
    case process_info(Pid, [status, message_queue_len]) of
        undefined -> true;
        Info -> Info =:= [{status, waiting}, {message_queue_len, 0}]
    end.

%% Like lab:wait_until, but without a pause. A day has hundreds of these moments, and each is over at once.
soon(Fun) -> Fun() orelse begin erlang:yield(), soon(Fun) end.
