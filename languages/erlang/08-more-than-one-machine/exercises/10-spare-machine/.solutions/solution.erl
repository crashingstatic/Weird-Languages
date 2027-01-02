-module(spare_machine).
-export([main/0, spare/0, handle/3]).

%% The log, how many copies of it were sent, and the answers that wait until a copy has arrived.
main() -> #{log => [], copies => 0, waiting => []}.

%% The latest copy, its number, and who's in charge.
spare() -> #{log => [], copy => 0, in_charge => false}.

handle(main, {copied, N}, #{waiting := Waiting} = S) ->
    {Ready, Later} = lists:partition(fun({Copy, _}) -> Copy =< N end, Waiting),
    {[Answer || {_, Answer} <- Ready], S#{waiting := Later}};

%% Main answers nothing on its own, not even what's in the log. If spare is in charge, it will never confirm.
handle(main, Question, #{log := Log, copies := N, waiting := Waiting} = S) ->
    {Answer, NewLog} = answer(Question, Log),
    {[{spare, {copy, N + 1, NewLog}}], S#{log := NewLog, copies := N + 1, waiting := [{N + 1, Answer} | Waiting]}};

handle(spare, take_over, S) -> {[], S#{in_charge := true}};
handle(spare, {copy, N, Log}, #{in_charge := false, copy := Last} = S) when N >= Last ->
    {[{main, {copied, N}}], S#{log := Log, copy := N}};
handle(spare, {copy, _, _}, S) -> {[], S};
handle(spare, Question, #{in_charge := true, log := Log} = S) ->
    {Answer, NewLog} = answer(Question, Log),
    {[Answer], S#{log := NewLog}};
handle(spare, _, S) -> {[], S}.

answer({log, Client, Id}, Log) -> {{Client, {log, Id, [Line || {_, Line} <- Log]}}, Log};
answer({post, Client, Id, Line}, Log) ->
    NewLog = case lists:keymember({Client, Id}, 1, Log) of
        true -> Log;
        false -> Log ++ [{{Client, Id}, Line}]
    end,
    {{Client, {done, Id}}, NewLog}.
