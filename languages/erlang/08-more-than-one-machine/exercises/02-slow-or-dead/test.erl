-module(test).
-export([questions/0]).
-import(slow_or_dead, [about/1, replace/2]).
-import(lab, [machines/1, cut/1, heal/1, unplug/1]).

questions() -> [
    {"It answers", fun() -> about(service()) end, alive},
    {"It has crashed", fun() -> Pid = service(), crash(Pid), about(Pid) end, dead},
    {"It's busy, and doesn't get to the ping", fun() -> about(busy_service()) end, cant_tell},
    {"The connection is cut", fun() -> Pid = service(), cut(node(Pid)), about(Pid) end, cant_tell},
    {"The connection was cut, and is back", fun() -> Pid = service(), cut(node(Pid)), heal(node(Pid)), about(Pid) end, alive},
    {"Somebody pulled the plug", fun() -> Pid = service(), unplug(node(Pid)), about(Pid) end, cant_tell},
    {"It has crashed. Replace it?",
     fun() -> Pid = service(), crash(Pid), replace(Pid, fun() -> a_new_one end) end, a_new_one},
    {"The connection is cut. Replace it?",
     fun() -> Pid = service(), cut(node(Pid)), replace(Pid, fun() -> a_new_one end) =:= Pid end, true}
].

%% A process on another machine
service() -> [Machine] = machines(1), spawn(Machine, fun answers/0).
answers() -> receive {ping, From, Ref} -> From ! {pong, Ref}, answers(); crash -> exit(a_bug) end.
busy_service() -> [Machine] = machines(1), spawn(Machine, fun() -> receive done_at_last -> answers() end end).

crash(Pid) -> Ref = monitor(process, Pid), Pid ! crash, receive {'DOWN', Ref, _, _, a_bug} -> ok end.
