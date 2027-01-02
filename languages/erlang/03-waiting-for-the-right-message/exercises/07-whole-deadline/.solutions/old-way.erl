-module(whole_deadline).
-export([read/2]).

%% A read that gives up after Ms milliseconds, for as long as there's something to read.
read(Clock, Ms) -> lines(Clock, Ms, []).

lines(Clock, Ms, Lines) ->
    case read_line(Clock, Ms) of
        {ok, ""} -> {ok, lists:reverse(Lines)};
        {ok, Line} -> lines(Clock, Ms, [Line | Lines]);
        too_late -> too_late
    end.

read_line(Clock, Ms) ->
    Alarm = make_ref(),
    Reminder = clock:remind(Clock, Ms, Alarm),
    receive
        Alarm -> too_late;
        {line, Line} ->
            clock:cancel(Clock, Reminder),
            receive Alarm -> ok after 0 -> ok end,
            {ok, Line}
    end.
