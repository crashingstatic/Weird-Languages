-module(whose_answer).
-export([ask/2, answer/1]).

ask(Service, City) ->
    Ref = make_ref(),
    Service ! {self(), Ref, City},
    Ref.

%% Ref has a value, so only one message in the world fits.
answer(Ref) ->
    receive {Ref, Degrees} -> Degrees end.
