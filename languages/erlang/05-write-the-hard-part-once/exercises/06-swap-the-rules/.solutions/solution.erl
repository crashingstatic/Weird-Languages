-module(swap_the_rules).
-export([start/2, ask/2, swap/3]).

%% The rules are a value, like the state. So put them where a server keeps what can change. To the server from
%% 05, the pair of both is the state.
start(State, Handle) -> back_to_before:start({State, Handle}, fun follow/2).

ask(Server, Question) -> back_to_before:ask(Server, {ask, Question}).

swap(Server, Handle, Convert) ->
    ok = back_to_before:ask(Server, {swap, Handle, Convert}),
    Server.

%% These rules never change, and follow the ones that do.
follow({ask, Question}, {State, Handle}) ->
    {Answer, NewState} = Handle(Question, State),
    {Answer, {NewState, Handle}};
follow({swap, Handle, Convert}, {State, _}) ->
    {ok, {Convert(State), Handle}}.
