-module(luck).
-export([fails/2, calls/3, find/3]).

fails({State, Handle}, Calls) ->
    try lists:foldl(fun(Question, S) -> {_, NewS} = Handle(Question, S), NewS end, State, Calls) of
        _ -> no
    catch
        _:Reason:Stack -> {Reason, Stack}
    end.

%% The next questions from the generator
calls(_Run, Choices, Length) ->
    seed_once(),
    [lists:nth(rand:uniform(length(Choices)), Choices) || _ <- lists:seq(1, Length)].

%% With a fixed seed at the start, the whole test is the same each time.
seed_once() ->
    case get(seeded) of
        undefined -> rand:seed(exsss, 42), put(seeded, true);
        true -> ok
    end.

find(Server, Choices, Runs) -> find(Server, Choices, 1, Runs).

find(_, _, Run, Runs) when Run > Runs -> none;
find(Server, Choices, Run, Runs) ->
    Calls = calls(Run, Choices, 40),
    case fails(Server, Calls) of
        no -> find(Server, Choices, Run + 1, Runs);
        {_, _} -> {Run, Calls}
    end.
