-module(test).
-export([questions/0]).
-import(the_lost_order, [find/2]).
-import(lab, [wait_until/1]).

questions() -> [
    {"Nobody has read it",
     fun() ->
         {Clerks, Clerk} = clerks(unread),
         [{Pid, Where}] = find(4711, Clerks),
         {Pid =:= Clerk, Where}
     end, {true, unread}},
    {"It's in somebody's notes",
     fun() ->
         {Clerks, Clerk} = clerks(noted),
         [{Pid, Where}] = find(4711, Clerks),
         {Pid =:= Clerk, Where}
     end, {true, noted}},
    {"Somebody is working on it",
     fun() ->
         {Clerks, Clerk} = clerks(in_use),
         [{Pid, Where}] = find(4711, Clerks),
         {Pid =:= Clerk, Where}
     end, {true, in_use}},
    {"An order that nobody has", fun() -> {Clerks, _} = clerks(unread), find(4712, Clerks) end, []}
].

%% Two hundred clerks, and the one among them who has order 4711 in this place. The others have orders, too.
clerks(Where) ->
    Places = [unread, noted, in_use],
    Others = [clerk(lists:nth(N rem 3 + 1, Places), {order, 20000 + N, tea}) || N <- lists:seq(1, 190)],
    Similar = [clerk(Place, {order, N, 4711}) || Place <- Places, N <- [47110, 14711, 471]],
    Clerk = clerk(Where, {order, 4711, pie}),
    Clerks = lists:sort(fun(A, B) -> erlang:phash2(A) =< erlang:phash2(B) end, [Clerk | Similar ++ Others]),
    wait_until(fun() -> lists:all(fun at_lunch/1, Clerks) end),
    {Clerks, Clerk}.
at_lunch(Pid) -> process_info(Pid, status) =:= {status, waiting}.

clerk(unread, Order) -> Pid = spawn(fun lunch/0), Pid ! {good_morning, 4711}, Pid ! Order, Pid;
clerk(noted, Order) -> spawn(fun() -> put(name, ann), put(desk, Order), lunch() end);
clerk(in_use, Order) -> spawn(fun() -> lunch(), print(Order) end).

lunch() -> receive this_never_comes -> ok end.
print(Order) -> io:format("~p~n", [Order]).
