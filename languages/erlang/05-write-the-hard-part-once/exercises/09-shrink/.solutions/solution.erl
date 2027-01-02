-module(shrink).
-export([smaller/2]).

%% smaller(Fails, Calls): a shorter list with the same bug. Nothing more can be left out of it.
smaller(Fails, Calls) ->
    Bug = same_bug:bug(Fails(Calls)),
    SameBug = fun(Fewer) ->
        case Fails(Fewer) of
            no -> false;
            Report -> same_bug:bug(Report) =:= Bug
        end
    end,
    smaller(SameBug, Calls, max(1, length(Calls) div 2)).

%% First large pieces, and then smaller ones. We're only done when a round with single calls changes nothing:
%% a call may be needed by another one that goes later.
smaller(SameBug, Calls, Size) ->
    case leave_out(SameBug, [], Calls, Size) of
        Calls when Size =:= 1 -> Calls;
        Fewer -> smaller(SameBug, Fewer, max(1, Size div 2))
    end.

%% Leaves out one piece after the other, if it's still the same bug without it. Needed is what has to stay.
leave_out(_, Needed, [], _) -> Needed;
leave_out(SameBug, Needed, Calls, Size) ->
    {Piece, Rest} = lists:split(min(Size, length(Calls)), Calls),
    case SameBug(Needed ++ Rest) of
        true -> leave_out(SameBug, Needed, Rest, Size);
        false -> leave_out(SameBug, Needed ++ Piece, Rest, Size)
    end.
