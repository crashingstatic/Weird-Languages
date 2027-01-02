-module(test).
-export([questions/0]).
-import(bad_network, [find/1]).

questions() -> [
    {"Ann waits until Bob has the copy, and then says done", fun() -> find(waits()) end, holds},
    {"Ann says done as soon as she has sent the copy", fun() -> proof(too_soon(), find(too_soon())) end, broken},
    {"Five machines choose a boss. Each votes for whoever asks first",
     fun() -> find(election(first_only, different_ones)) end, holds},
    {"Five machines choose a boss. Each votes for everyone who asks",
     fun() -> S = election(everyone, different_ones), proof(S, find(S)) end, broken},
    {"Each votes only once. Three votes make a boss, but nobody looks at whose votes they are",
     fun() -> S = election(first_only, all), proof(S, find(S)) end, broken},
    {"Two values, one after the other, for three copies. Each copy keeps the higher version",
     fun() -> find(copies(highest)) end, holds},
    {"Each copy keeps whatever came last", fun() -> S = copies(latest), proof(S, find(S)) end, broken},
    {"Is it the same answer every time?",
     fun() -> S = election(everyone, different_ones), find(S) =:= find(S) end, true}
].

%% Ann gets a value. Bob has to have a copy before the client hears that it's done.
waits() ->
    (too_soon())#{handle := fun
        (ann, {write, V}, _) -> {[{bob, {copy, V}}], V};
        (ann, {copied, V}, V) -> {[{client, {done, V}}], V};
        (bob, {copy, V}, _) -> {[{ann, {copied, V}}], V};
        (client, {done, V}, _) -> {[], V}
    end}.
too_soon() ->
    #{nodes => #{ann => none, bob => none, client => none},
      sent => [{ann, {write, 7}}],
      handle => fun
          (ann, {write, V}, _) -> {[{bob, {copy, V}}, {client, {done, V}}], V};
          (bob, {copy, V}, _) -> {[], V};
          (client, {done, V}, _) -> {[], V}
      end,
      promise => fun(#{bob := Copy, client := Done}) -> Done =:= none orelse Done =:= Copy end}.

%% Ann and Bob both want to be the boss, and ask everybody. Three of five votes are enough. There may be one boss.
election(Vote, Count) ->
    Everybody = [ann, bob, cleo, dan, eve],
    Node = #{voted_for => [], votes => []},
    #{nodes => #{Name => Node || Name <- Everybody},
      sent => [{To, {vote_for_me, From}} || To <- Everybody, From <- [ann, bob]],
      handle => fun
          (Me, {vote_for_me, From}, #{voted_for := Before} = S) ->
              case Vote =:= everyone orelse Before =:= [] orelse Before =:= [From] of
                  true -> {[{From, {my_vote, Me}}], S#{voted_for := [From]}};
                  false -> {[], S}
              end;
          (_, {my_vote, From}, #{votes := Votes} = S) ->
              {[], S#{votes := case Count of different_ones -> lists:usort([From | Votes]); all -> [From | Votes] end}}
      end,
      promise => fun(Nodes) -> length([boss || #{votes := Votes} <- maps:values(Nodes), length(Votes) >= 3]) =< 1 end}.

%% The writer sends version 1 to three copies. When two have it, it sends version 2. When two have that, it's done,
%% and two of them must have it from then on.
copies(Keep) ->
    Copies = [ann, bob, cleo],
    All = fun(Version) -> [{Copy, {store, Version}} || Copy <- Copies] end,
    #{nodes => #{ann => 0, bob => 0, cleo => 0, writer => {1, []}},
      sent => All(1),
      handle => fun
          (writer, {stored, Version, By}, {Version, Others}) ->
              case lists:usort([By | Others]) of
                  Two when length(Two) < 2 -> {[], {Version, Two}};
                  _ when Version =:= 1 -> {All(2), {2, []}};
                  _ -> {[], done}
              end;
          (writer, _, State) -> {[], State};
          (Me, {store, New}, Old) when Keep =:= latest; New >= Old -> {[{writer, {stored, New, Me}}], New};
          (Me, {store, New}, Old) -> {[{writer, {stored, New, Me}}], Old}
      end,
      promise => fun(#{writer := Writer} = Nodes) ->
          Writer =/= done orelse length([C || C <- Copies, maps:get(C, Nodes) =:= 2]) >= 2
      end}.

%% Do these arrivals break the promise, and is each one necessary?
proof(System, {broken, Arrivals}) ->
    case replay(System, Arrivals) of
        broken ->
            case [A || {A, Others} <- without_one(Arrivals), replay(System, Others) =:= broken] of
                [] -> broken;
                [A | _] -> {not_necessary, A, in, Arrivals}
            end;
        Problem -> Problem
    end;
proof(_, Answer) -> Answer.

without_one(List) -> [{lists:nth(N, List), lists:sublist(List, N - 1) ++ lists:nthtail(N, List)} || N <- lists:seq(1, length(List))].

replay(#{nodes := Nodes, sent := Sent} = System, Arrivals) -> replay(System, Arrivals, Nodes, Sent).
replay(#{promise := Promise, handle := Handle} = System, Arrivals, Nodes, Sent) ->
    case {Promise(Nodes), Arrivals} of
        {false, _} -> broken;
        {true, []} -> the_promise_still_holds;
        {true, [{To, Message} = Arrival | Later]} ->
            case lists:member(Arrival, Sent) of
                true ->
                    {New, State} = Handle(To, Message, maps:get(To, Nodes)),
                    replay(System, Later, Nodes#{To := State}, New ++ Sent);
                false -> {nobody_has_sent, Arrival}
            end
    end.
