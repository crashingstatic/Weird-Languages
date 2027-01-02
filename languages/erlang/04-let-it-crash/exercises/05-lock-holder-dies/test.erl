-module(test).
-export([questions/0]).
-import(lock_holder_dies, [new/0, with/2]).
-import(lab, [gate/0, open/1, wait/1, gone/1, within/2, wait_until/1]).

questions() -> [
    {"Two visits, one after the other",
     fun() -> Lock = new(), [with(Lock, fun() -> tea end), with(Lock, fun() -> cake end)] end, [tea, cake]},
    {"Ann is inside. Can Bob come in?",
     fun() -> Lock = new(), _Ann = goes_in(Lock), within(300, fun() -> with(Lock, fun() -> bob end) end) end,
     too_long},
    {"Ann leaves. Can Bob come in now?",
     fun() ->
         Lock = new(),
         Ann = goes_in(Lock),
         leaves(Ann),
         within(2000, fun() -> with(Lock, fun() -> bob end) end)
     end, bob},
    {"It crashes inside, and somebody catches that. Can they come in again?",
     fun() ->
         Lock = new(),
         oops = try with(Lock, fun() -> error(oops) end) catch error:Why -> Why end,
         within(2000, fun() -> with(Lock, fun() -> again end) end)
     end, again},
    {"Ann was killed while she was inside. Can Bob come in?",
     fun() ->
         Lock = new(),
         Ann = goes_in(Lock),
         exit(Ann, kill),
         within(2000, fun() -> with(Lock, fun() -> bob end) end)
     end, bob},
    {"Bob is next, and is killed while he waits. Then Ann leaves. Can Cat come in?",
     fun() ->
         Lock = new(),
         Ann = goes_in(Lock),
         Bob = waits_for(Lock),
         exit(Bob, kill),
         true = gone(Bob),
         leaves(Ann),
         within(2000, fun() -> with(Lock, fun() -> cat end) end)
     end, cat},
    {"Ann has left, and Bob is inside. Now Ann is killed. Can Cat come in?",
     fun() ->
         Lock = new(),
         Ann = goes_in(Lock),
         leaves(Ann),
         _Bob = goes_in(Lock),
         exit(Ann, kill),
         true = gone(Ann),
         within(300, fun() -> with(Lock, fun() -> cat end) end)
     end, too_long},
    {"Ann, Bob and Cat come one after the other. Who's first?",
     fun() ->
         Lock = new(),
         Dora = goes_in(Lock),
         Me = self(),
         [waits_and_says(Lock, Me, Name) || Name <- [ann, bob, cat]],
         leaves(Dora),
         [receive {inside, Name} -> Name end || _ <- [1, 2, 3]]
     end, [ann, bob, cat]}
].

%% Starts a process that goes in, and stays there. Returns its pid when it's inside.
goes_in(Lock) ->
    Me = self(),
    Pid = spawn(fun() ->
        with(Lock, fun() -> Me ! {inside, self()}, receive leave -> ok end end),
        Me ! {outside, self()},
        receive this_never_comes -> ok end
    end),
    receive {inside, Pid} -> Pid end.

%% Returns when that process is outside. It goes on living there.
leaves(Pid) -> Pid ! leave, receive {outside, Pid} -> ok end.

%% Starts a process that wants to go in, and has to wait.
waits_for(Lock) -> waiting(spawn(fun() -> with(Lock, fun() -> receive this_never_comes -> ok end end) end)).
waits_and_says(Lock, To, Name) -> waiting(spawn(fun() -> with(Lock, fun() -> To ! {inside, Name} end) end)).

waiting(Pid) -> wait_until(fun() -> process_info(Pid, status) =:= {status, waiting} end), Pid.
