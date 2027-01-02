-module(bad_line).
-export([sender/1, tick/1, heard/2, receiver/0, arrived/2]).

%% Every message has a number, and the time when it was last sent. {Now, [{Number, Message, Sent}]}
sender(Messages) -> {0, [{N, Message, never} || {N, Message} <- lists:enumerate(Messages)]}.

%% Everything that nobody has confirmed goes out again, but only after enough time for a round trip.
tick({Now, Waiting}) ->
    {Due, NotYet} = lists:partition(fun({_, _, Sent}) -> Sent =:= never orelse Now - Sent > 30 end, Waiting),
    {[{N, Message} || {N, Message, _} <- Due], {Now + 1, [{N, Message, Now} || {N, Message, _} <- Due] ++ NotYet}}.

heard({got, N}, {Now, Waiting}) -> {Now, lists:keydelete(N, 1, Waiting)}.

%% The number that has to come next, and whatever came too early. {Next, #{Number => Message}}
receiver() -> {1, #{}}.

%% It confirms everything, also what it knows already. Otherwise a lost confirmation would never be replaced.
arrived({N, _}, {Next, Early}) when N < Next -> {[], [{got, N}], {Next, Early}};
arrived({N, Message}, {Next, Early}) ->
    {Messages, Receiver} = hand_out(Next, Early#{N => Message}),
    {Messages, [{got, N}], Receiver}.

hand_out(Next, Early) ->
    case maps:take(Next, Early) of
        {Message, Rest} -> {Messages, Receiver} = hand_out(Next + 1, Rest), {[Message | Messages], Receiver};
        error -> {[], {Next, Early}}
    end.
