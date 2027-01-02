-module(test).
-export([questions/0]).
-import(know_when_to_quit, [keep/2]).
-import(lab, [calm/0, gone/1]).

questions() -> [
    {"It crashes once an hour. What do we hear within two days, and how often was it started?",
     fun() ->
         {C, Tries} = {clock:start(), counters:new(1, [])},
         Keeper = keeper(C, fun() -> crash_after(hour(), C, Tries) end),
         passes(48, hour(), C), {heard_from(Keeper), counters:get(Tries, 1)}
     end, {nothing, 49}},
    {"Once an hour, it crashes three times in a row. What do we hear within two days?",
     fun() ->
         {C, Tries} = {clock:start(), counters:new(1, [])},
         Keeper = keeper(C, fun() -> crash_after(three_times_in_a_row(Tries), C, Tries) end),
         passes(48, hour(), C), heard_from(Keeper)
     end, nothing},
    {"A file is missing, so it crashes at once. What do we hear within a minute? Under 100 tries?",
     fun() ->
         {C, Tries} = {clock:start(), counters:new(1, [])},
         Keeper = keeper(C, fun() -> crash_after(0, C, Tries) end),
         passes(60, 1000, C), {heard_from(Keeper), counters:get(Tries, 1) < 100}
     end, {{gave_up, it_crashed}, true}},
    {"The password is wrong, so it crashes after five seconds. What do we hear within a minute?",
     fun() ->
         {C, Tries} = {clock:start(), counters:new(1, [])},
         Keeper = keeper(C, fun() -> crash_after(5000, C, Tries) end),
         passes(60, 1000, C), heard_from(Keeper)
     end, {gave_up, it_crashed}},
    {"After two days with a crash every hour, a file is missing. What do we hear within a minute?",
     fun() ->
         {C, Tries} = {clock:start(), counters:new(1, [])},
         Keeper = keeper(C, fun() -> crash_after(hourly_for_two_days(Tries), C, Tries) end),
         passes(48, hour(), C), passes(60, 1000, C), heard_from(Keeper)
     end, {gave_up, it_crashed}},
    {"It doesn't crash, but it's always done at once",
     fun() ->
         C = clock:start(),
         Keeper = keeper(C, fun() -> ok end),
         passes(60, 1000, C), heard_from(Keeper)
     end, {gave_up, normal}},
    {"Password 1 is wrong, and 2 is right. The upper keep asks for a new one. Which one works in the end?",
     fun() ->
         {C, Passwords, Me} = {clock:start(), counters:new(1, []), self()},
         keeper(C, fun() ->
             Password = next(Passwords),
             keep(C, fun() -> log_in(Password), Me ! {it_works, Password}, receive never -> ok end end)
         end),
         passes(120, 1000, C),
         receive {it_works, Password} -> Password after 0 -> none end
     end, 2},
    {"One keep runs another, and the upper one is killed. Who's still there?",
     fun() ->
         {C, Me} = {clock:start(), self()},
         {Keeper, _} = keeper(C, fun() ->
             Me ! {here, self()},
             keep(C, fun() -> Me ! {here, self()}, receive never -> ok end end)
         end),
         Below = [receive {here, Pid} -> Pid end || _ <- [1, 2]],
         exit(Keeper, kill),
         [Pid || Pid <- [Keeper | Below], not gone(Pid)]
     end, []}
].

%% What the function does that we keep running: it crashes after some time.
crash_after(Ms, Clock, Tries) ->
    case next(Tries) of
        1000 -> receive never -> ok end;     % that's enough. Otherwise, this could go on forever
        _ when Ms > 0 -> clock:remind(Clock, Ms, now), receive now -> exit(it_crashed) end;
        _ -> exit(it_crashed)
    end.
three_times_in_a_row(Tries) -> case counters:get(Tries, 1) rem 3 of 0 -> hour(); _ -> 0 end.
hourly_for_two_days(Tries) -> case counters:get(Tries, 1) < 48 of true -> hour(); false -> 0 end.
log_in(Password) -> Password > 1 orelse exit(wrong_password).

next(Counter) -> counters:add(Counter, 1, 1), counters:get(Counter, 1).
hour() -> 60 * 60 * 1000.

%% A process that only runs keep.
keeper(Clock, Fun) -> spawn_monitor(fun() -> keep(Clock, Fun) end).
heard_from({_, Ref}) -> receive {'DOWN', Ref, process, _, Why} -> Why after 0 -> nothing end.

%% Lets time pass, in steps, and gives everybody the chance to do something after each.
passes(Times, Ms, Clock) -> calm(), [begin clock:pass(Clock, Ms), calm() end || _ <- lists:seq(1, Times)].
