-module(test).
-export([questions/0]).
-import(is_this_normal, [start/0]).
-import(lab, [wait_until/1]).

questions() -> [
    {"The web server is killed",
     fun() -> {ok, S} = start(), after_this(S, web_server, fun() -> exit(whereis(web_server), kill) end) end,
     it_comes_back},
    {"The web server stops, because somebody has made a mistake in its loop",
     fun() -> {ok, S} = start(), after_this(S, web_server, fun() -> web_server ! stop end) end,
     it_comes_back},
    {"The backup is killed halfway",
     fun() ->
         {ok, S} = start(),
         after_this(S, backup, fun() -> backup ! {copy, a}, exit(whereis(backup), kill) end)
     end, it_comes_back},
    {"The backup has copied three files. What does somebody hear who watches it?",
     fun() ->
         {ok, _} = start(),
         Ref = monitor(process, backup),
         [backup ! Message || Message <- [{copy, a}, {copy, b}, {copy, c}, that_was_the_last]],
         receive {'DOWN', Ref, process, _, Why} -> number_in(Why) end
     end, 3},
    {"And what happens then?",
     fun() ->
         {ok, S} = start(),
         after_this(S, backup, fun() -> backup ! {copy, a}, backup ! that_was_the_last end)
     end, it_stays_away},
    {"The forecast is there",
     fun() -> {ok, S} = start(), after_this(S, forecast, fun() -> forecast ! {weather, rain} end) end,
     it_stays_away},
    {"The other company isn't available",
     fun() -> {ok, S} = start(), after_this(S, forecast, fun() -> exit(whereis(forecast), timeout) end) end,
     it_stays_away}
].

%% Does it, waits until the supervisor has noticed that this child is gone, and says what it did about that.
after_this(Supervisor, Name, Fun) ->
    Old = whereis(Name),
    Fun(),
    wait_until(fun() -> not is_process_alive(Old) andalso child(Supervisor, Name) =/= Old end),
    case child(Supervisor, Name) of
        Pid when is_pid(Pid) -> it_comes_back;
        _ -> it_stays_away
    end.

child(Supervisor, Name) ->
    case lists:keyfind(Name, 1, supervisor:which_children(Supervisor)) of
        {Name, Pid, _, _} -> Pid;
        false -> none
    end.

number_in(Tuple) when is_tuple(Tuple) -> hd([N || N <- tuple_to_list(Tuple), is_integer(N)] ++ [Tuple]);
number_in(Other) -> Other.
