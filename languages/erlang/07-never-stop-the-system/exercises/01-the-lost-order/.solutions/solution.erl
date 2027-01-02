-module(the_lost_order).
-export([find/2]).

%% Which of these processes has the order with this number, and where?
find(Number, Pids) ->
    [{Pid, unread} || Pid <- Pids, unread(Number, Pid)] ++
    [{Pid, noted} || Pid <- Pids, noted(Number, Pid)] ++
    [{Pid, in_use} || Pid <- Pids, in_use(Number, Pid)].

unread(Number, Pid) ->
    {_, Messages} = process_info(Pid, messages),
    lists:any(fun(Message) -> is_order(Number, Message) end, Messages).

%% The notes are pairs of a key and a value.
noted(Number, Pid) ->
    {_, Notes} = process_info(Pid, dictionary),
    lists:any(fun({_Key, Value}) -> is_order(Number, Value) end, Notes).

%% The text has all values of the unfinished functions. The number alone could also be part of another one.
in_use(Number, Pid) ->
    {_, Text} = process_info(Pid, backtrace),
    string:find(Text, io_lib:format("{order,~b,", [Number])) =/= nomatch.

is_order(Number, {order, Number, _}) -> true;
is_order(_, _) -> false.
