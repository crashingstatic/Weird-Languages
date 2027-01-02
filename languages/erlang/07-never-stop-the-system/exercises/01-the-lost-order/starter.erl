-module(the_lost_order).
-export([find/2]).

%% Which of these processes has the order with this number, and where? Replace each ?___.
find(Number, Pids) ->
    [{Pid, unread} || Pid <- Pids, unread(Number, Pid)] ++
    [{Pid, noted} || Pid <- Pids, noted(Number, Pid)] ++
    [{Pid, in_use} || Pid <- Pids, in_use(Number, Pid)].

unread(Number, Pid) ->
    {_, Messages} = process_info(Pid, ?___),
    lists:any(fun(Message) -> is_order(Number, Message) end, Messages).

noted(Number, Pid) ->
    {_, Notes} = process_info(Pid, ?___),
    lists:any(fun(Note) -> ?___ end, Notes).

in_use(Number, Pid) ->
    {_, Text} = process_info(Pid, ?___),
    string:find(Text, ?___) =/= nomatch.

is_order(Number, {order, Number, _}) -> true;
is_order(_, _) -> false.
