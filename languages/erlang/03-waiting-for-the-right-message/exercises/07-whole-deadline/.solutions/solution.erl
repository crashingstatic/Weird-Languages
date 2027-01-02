-module(whole_deadline).
-export([read/2]).

%% There's one alarm for the whole request. The alarm is a reference, so it can't be mistaken for another.
read(Clock, Ms) ->
    Alarm = make_ref(),
    Reminder = clock:remind(Clock, Ms, Alarm),
    Result = lines(Alarm, []),
    clock:cancel(Clock, Reminder),
    receive Alarm -> ok after 0 -> ok end,    % it may have come just before we canceled it
    Result.

%% No line can move the alarm.
lines(Alarm, Lines) ->
    receive
        Alarm -> too_late;
        {line, ""} -> {ok, lists:reverse(Lines)};
        {line, Line} -> lines(Alarm, [Line | Lines])
    end.
