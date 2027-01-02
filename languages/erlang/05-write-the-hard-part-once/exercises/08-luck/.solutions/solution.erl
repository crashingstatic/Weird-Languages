-module(luck).
-export([fails/2, calls/3, find/3]).

%% fails(Server, Calls): {Reason, Stack} if one of these questions crashes the server, or else no.
%% There's no process. The special half has never needed one.
fails({State, Handle}, Calls) ->
    try lists:foldl(fun(Question, S) -> {_, NewS} = Handle(Question, S), NewS end, State, Calls) of
        _ -> no
    catch
        _:Reason:Stack -> {Reason, Stack}
    end.

%% calls(Run, Choices, Length): the questions of run number Run. Each run has its own generator, which begins
%% with the number of the run. So nothing else can have an influence.
calls(Run, Choices, Length) ->
    N = length(Choices),
    Pick = fun(_, Random) -> {I, Next} = rand:uniform_s(N, Random), {lists:nth(I, Choices), Next} end,
    {Calls, _} = lists:mapfoldl(Pick, rand:seed_s(exsss, Run), lists:seq(1, Length)),
    Calls.

%% find(Server, Choices, Runs): {Run, Calls} of the first run that crashes, or none. A run has 40 questions.
find(Server, Choices, Runs) -> find(Server, Choices, 1, Runs).

find(_, _, Run, Runs) when Run > Runs -> none;
find(Server, Choices, Run, Runs) ->
    Calls = calls(Run, Choices, 40),
    case fails(Server, Calls) of
        no -> find(Server, Choices, Run + 1, Runs);
        {_, _} -> {Run, Calls}
    end.
