-module(two_of_three).
-export([start/1, write/3, read/2]).

%% A copy has a value.
start(Send) -> spawn(fun() -> copy(Send, none) end).

copy(Send, Value) ->
    receive
        {read, From, Ref} -> Send(From, {Ref, Value}), copy(Send, Value);
        {store, From, Ref, New} -> Send(From, {Ref, stored}), copy(Send, New)
    end.

%% Store it in all copies that can be reached.
write(Send, Copies, Value) ->
    [ask(Send, Copy, fun(Ref) -> {store, self(), Ref, Value} end) || Copy <- Copies],
    ok.

%% Read it from the first copy that can be reached.
read(Send, [Copy | Others]) ->
    case ask(Send, Copy, fun(Ref) -> {read, self(), Ref} end) of
        {ok, Value} -> Value;
        no_answer -> read(Send, Others ++ [Copy])
    end.

ask(Send, Copy, Question) ->
    Ref = make_ref(),
    Send(Copy, Question(Ref)),
    receive {Ref, Answer} -> {ok, Answer} after 100 -> no_answer end.
