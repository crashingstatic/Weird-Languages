-module(attacks).
-export([go/0]).
go() ->
    logger:set_primary_config(level, none),
    a("ordinary", [{nobody, "login ann tulip"}, {nobody, "login ann rose"}, {"bob", "read 1"}, {"ann", "read 1"}, {"bob", "pay ann 5"}, {"bob", "pay ann 50"}, {"root", "read 1"}]),
    a("1 somebody who has just joined reads everything", [{nobody, "join eve x"}, {"eve", "read 1"}]),
    a("2 nobody pays 1000, and eve has them", [{nobody, "join eve x"}, {nobody, "pay eve 1000"}]),
    a("3 four bad numbers, and the service is gone for everybody", [{"bob", "pay ann x"} || _ <- [1, 2, 3, 4]] ++ [{"ann", "read 1"}]),
    start(), Before = erlang:system_info(atom_count), [server:ask(nobody, "cmd" ++ integer_to_list(N)) || N <- lists:seq(1, 10000)],
    io:format("4 atoms after 10000 unknown commands: ~b more, and the limit is ~b~n", [erlang:system_info(atom_count) - Before, erlang:system_info(atom_limit)]), stop(),
    logger:set_primary_config(level, error), {ok, _} = logger:remove_handler(default), 0.
a(Name, Lines) ->
    start(), io:format("~ts~n", [Name]),
    [io:format("  ~p: ~ts  ->  ~tp~n", [C, L, try server:ask(C, L) catch exit:{{W, _}, _} -> {crashed, W}; exit:{W, _} -> W end]) || {C, L} <- Lines, timer:sleep(20) =:= ok],
    try io:format("  [all coins: ~p]~n", [server:total()]) catch _:_ -> io:format("  [no service]~n") end, stop().
start() -> process_flag(trap_exit, true), {ok, _} = top:start(), ok.
stop() -> case whereis(top) of undefined -> ok; P -> exit(P, shutdown), M = monitor(process, P), receive {'DOWN', M, _, _, _} -> ok end end.
