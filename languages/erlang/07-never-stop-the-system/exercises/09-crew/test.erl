-module(test).
-export([questions/0]).
-import(crew, [run/3]).
-import(lab, [gate/0, open/1, wait/1, wait_until/1]).

questions() -> [
    {"Five easy jobs for two workers",
     fun() -> run(fun(N) -> N * 2 end, [5, 1, 4, 2, 3], crew_of(2, 1)) end,
     [{5, {ok, 10}}, {1, {ok, 2}}, {4, {ok, 8}}, {2, {ok, 4}}, {3, {ok, 6}}]},
    {"Nothing to do", fun() -> run(fun(N) -> N end, [], crew_of(2, 1)) end, []},
    {"The first job takes until all the others are done",
     fun() ->
         Done = counters:new(1, []),
         Work = fun(slow) -> wait_until(fun() -> counters:get(Done, 1) =:= 9 end), nine_done;
                   (_) -> counters:add(Done, 1, 1), done
                end,
         hd(run(Work, [slow | lists:seq(1, 9)], (crew_of(2, 1))#{time := 2000}))
     end, {slow, {ok, nine_done}}},
    {"Three workers, and three jobs that wait for each other",
     fun() ->
         Gates = #{1 => gate(), 2 => gate(), 3 => gate()},
         Work = fun(N) ->
             open(maps:get(N, Gates)),
             [wait(Gate) || Gate <- maps:values(Gates)],
             all_here
         end,
         run(Work, [1, 2, 3], crew_of(3, 1))
     end, [{1, {ok, all_here}}, {2, {ok, all_here}}, {3, {ok, all_here}}]},
    {"Sixty jobs for three workers. How many are under way at most?",
     fun() ->
         Busy = counters:new(1, []),
         Work = fun(_) ->
             counters:add(Busy, 1, 1),
             erlang:yield(),
             Now = counters:get(Busy, 1),
             counters:sub(Busy, 1, 1),
             Now
         end,
         Most = lists:max([Now || {_, {ok, Now}} <- run(Work, lists:seq(1, 60), crew_of(3, 1))]),
         if Most =< 3 -> three_or_fewer; true -> Most end
     end, three_or_fewer},
    {"One never ends, one eats all the memory, one crashes, and the fourth works",
     fun() ->
         Ends = run(fun bad_job/1, [endless, hungry, wrong, fine], crew_of(2, 1)),
         [{Job, short(End)} || {Job, End} <- Ends]
     end,
     [{endless, {gave_up, too_long}}, {hungry, {gave_up, too_big}}, {wrong, {gave_up, {crashed, badarith}}},
      {fine, {ok, done}}]},
    {"Ten jobs that kill whoever works on them, and then one that works",
     fun() ->
         Jobs = [{deadly, N} || N <- lists:seq(1, 10)] ++ [fine],
         lists:last(run(fun bad_job/1, Jobs, crew_of(2, 1)))
     end, {fine, {ok, done}}},
    {"A job that only works at the third try",
     fun() -> Tries = counters:new(1, []), run(third_time(Tries), [pie], crew_of(2, 3)) end,
     [{pie, {ok, {done_at_try, 3}}}]},
    {"The same job, with a crew that only tries twice",
     fun() ->
         Tries = counters:new(1, []),
         [{pie, End}] = run(third_time(Tries), [pie], crew_of(2, 2)),
         {short(End), {tries, counters:get(Tries, 1)}}
     end, {{gave_up, {crashed, {not_yet, 2}}}, {tries, 2}}},
    {"Three jobs that are equal",
     fun() ->
         Count = counters:new(1, []),
         Work = fun(pie) -> counters:add(Count, 1, 1), baked end,
         {run(Work, [pie, pie, pie], crew_of(2, 1)), {baked, counters:get(Count, 1)}}
     end, {[{pie, {ok, baked}}, {pie, {ok, baked}}, {pie, {ok, baked}}], {baked, 3}}}
].

crew_of(Workers, Tries) -> #{workers => Workers, tries => Tries, time => 1000, memory => 10_000_000}.

bad_job(endless) -> around();
bad_job(hungry) -> eats([]);
bad_job(wrong) -> 1 div list_to_integer("0");
bad_job({deadly, _}) -> exit(self(), kill), receive never -> ok end;
bad_job(fine) -> done.

around() -> around().
eats(Everything) -> eats([Everything | Everything]).

third_time(Tries) ->
    fun(pie) ->
        counters:add(Tries, 1, 1),
        case counters:get(Tries, 1) of
            3 -> {done_at_try, 3};
            N -> error({not_yet, N})
        end
    end.

%% A report without its stack.
short({gave_up, {crashed, {Reason, _}}}) -> {gave_up, {crashed, Reason}};
short(End) -> End.
