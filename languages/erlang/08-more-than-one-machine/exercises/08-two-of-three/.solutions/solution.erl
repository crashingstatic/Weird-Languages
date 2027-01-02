-module(two_of_three).
-export([start/1, write/3, read/2]).

%% A copy has a version and a value. It never goes back to an older version, whatever arrives late.
start(Send) -> spawn(fun() -> copy(Send, {0, none}) end).

copy(Send, {Version, _} = Mine) ->
    receive
        {read, From, Ref} -> Send(From, {Ref, self(), Mine}), copy(Send, Mine);
        {store, From, Ref, {V, _} = New} when V > Version -> Send(From, {Ref, self(), stored}), copy(Send, New);
        {store, From, Ref, _} -> Send(From, {Ref, self(), stored}), copy(Send, Mine)
    end.

write(Send, Copies, Value) ->
    {Version, _} = newest(Send, Copies),
    store(Send, Copies, {Version + 1, Value}).

%% Before anybody hears about this value, two copies have it.
read(Send, Copies) ->
    {_, Value} = Newest = newest(Send, Copies),
    store(Send, Copies, Newest),
    Value.

%% Any two copies have one in common with the two that stored the last value.
newest(Send, Copies) -> lists:max([Copy || {_, Copy} <- from_two(Send, Copies, fun(Ref) -> {read, self(), Ref} end)]).

store(Send, Copies, New) -> from_two(Send, Copies, fun(Ref) -> {store, self(), Ref, New} end), ok.

%% Asks all three again and again, until two different ones have answered.
from_two(Send, Copies, Question) -> Ref = make_ref(), ask(Send, Copies, Question(Ref), Ref, #{}).

ask(Send, Copies, Question, Ref, Answers) ->
    [Send(Copy, Question) || Copy <- Copies],
    wait(Send, Copies, Question, Ref, Answers).

wait(_, _, _, _, Answers) when map_size(Answers) =:= 2 -> maps:to_list(Answers);
wait(Send, Copies, Question, Ref, Answers) ->
    receive {Ref, Copy, Answer} -> wait(Send, Copies, Question, Ref, Answers#{Copy => Answer})
    after 50 -> ask(Send, Copies, Question, Ref, Answers) end.
