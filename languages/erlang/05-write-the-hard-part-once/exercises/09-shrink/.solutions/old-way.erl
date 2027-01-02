-module(shrink).
-export([smaller/2]).

%% Leave out what you can, as long as it still fails. First large pieces, and then smaller ones.
smaller(Fails, Calls) -> smaller(Fails, Calls, max(1, length(Calls) div 2)).

smaller(Fails, Calls, Size) ->
    case leave_out(Fails, [], Calls, Size) of
        Calls when Size =:= 1 -> Calls;
        Fewer -> smaller(Fails, Fewer, max(1, Size div 2))
    end.

leave_out(_, Needed, [], _) -> Needed;
leave_out(Fails, Needed, Calls, Size) ->
    {Piece, Rest} = lists:split(min(Size, length(Calls)), Calls),
    case Fails(Needed ++ Rest) of
        no -> leave_out(Fails, Needed ++ Piece, Rest, Size);
        _ -> leave_out(Fails, Needed, Rest, Size)
    end.
