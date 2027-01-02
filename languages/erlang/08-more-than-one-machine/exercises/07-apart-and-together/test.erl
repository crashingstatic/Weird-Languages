-module(test).
-export([questions/0]).
-import(apart_and_together, [new/0, enter/2, leave/2, merge/2, inside/1]).

questions() -> [
    {"Nobody has come yet", fun() -> inside(new()) end, 0},
    {"Three in and one out, at the same door",
     fun() -> inside(leave(north, came_in(north, 3))) end, 2},
    {"Three in the north, and two in the south. Then the computers meet",
     fun() -> inside(merge(came_in(north, 3), came_in(south, 2))) end, 5},
    {"They meet twice",
     fun() ->
         {North, South} = {came_in(north, 3), came_in(south, 2)},
         inside(merge(merge(North, South), merge(South, North)))
     end, 5},
    {"All three came in at the north door, and left at the south door",
     fun() -> South = leave(south, leave(south, leave(south, new()))), inside(merge(came_in(north, 3), South)) end, 0},
    {"The south gets an old count, after it has heard the new one",
     fun() ->
         Old = came_in(north, 3),
         New = leave(north, Old),
         South = merge(merge(new(), New), Old),
         inside(South)
     end, 2},
    {"Four doors, and 200 days on which anything can happen. On which days does somebody get it wrong?",
     fun() -> [Day || Day <- lists:seq(1, 200), wrong(a_day(Day))] end, []},
    {"100,000 visitors. Is the count still small?",
     fun() -> byte_size(term_to_binary(merge(came_in(north, 50000), came_in(south, 50000)))) =< 1000 end, true}
].

came_in(Door, N) -> lists:foldl(fun(_, Count) -> enter(Door, Count) end, new(), lists:seq(1, N)).

%% A day has 60 events. The same number always makes the same day. Each computer has its count, and next to it
%% the set of all events that it has heard of. A count that's sent may come from earlier in the day.
a_day(Day) ->
    Doors = [north, south, east, west],
    Start = #{Door => {new(), #{}} || Door <- Doors},
    {Computers, _, _} = lists:foldl(fun happens/2, {Start, [Start], rand:seed_s(exsss, Day)}, lists:seq(1, 60)),
    maps:values(Computers).

happens(Event, {Computers, Earlier, Luck0}) ->
    {What, Luck1} = rand:uniform_s(3, Luck0),
    {Here, Luck2} = one_of(maps:keys(Computers), Luck1),
    {There, Luck3} = one_of(maps:keys(Computers), Luck2),
    {Then, Luck4} = one_of([Computers | Earlier], Luck3),
    #{Here := {Count, Heard}} = Computers,
    #{There := {OtherCount, OtherHeard}} = Then,
    New = case What of
        1 -> {enter(Here, Count), Heard#{Event => 1}};
        2 -> {leave(Here, Count), Heard#{Event => -1}};
        3 -> {merge(Count, OtherCount), maps:merge(Heard, OtherHeard)}
    end,
    {Computers#{Here := New}, [Computers | Earlier], Luck4}.

one_of(List, Luck) -> {N, Luck1} = rand:uniform_s(length(List), Luck), {lists:nth(N, List), Luck1}.

wrong(Computers) -> lists:any(fun({Count, Heard}) -> inside(Count) =/= lists:sum(maps:values(Heard)) end, Computers).
