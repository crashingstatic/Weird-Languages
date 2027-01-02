-module(test).
-export([questions/0]).
-import(change_the_engine, [upgrade/3]).
-import(lab, [calm/0]).

questions() -> [
    {"Two cars, then the new version, and another car",
     fun() ->
         version(1),
         [Garage] = upgrade(garage, [garage(2)], fun() -> version(2) end),
         gen_server:call(Garage, arrives)
     end, #{cars => 3, most => 3}},
    {"The barrier has been connected since this morning",
     fun() ->
         version(1),
         Garage = garage(2),
         Ref = monitor(process, Garage),
         upgrade(garage, [Garage], fun() -> version(2) end),
         receive {'DOWN', Ref, process, Garage, _} -> disconnected
         after 0 -> gen_server:call(Garage, arrives)
         end
     end, #{cars => 3, most => 3}},
    {"A car arrives right after the new code has been loaded",
     fun() ->
         version(1),
         Garage = garage(2),
         upgrade(garage, [Garage], fun() -> version(2), car(Garage) end),
         told(1)
     end, [#{cars => 3, most => 3}]},
    {"Three garages, and a car arrives at each, right after the new code has been loaded",
     fun() ->
         version(1),
         Garages = [garage(2), garage(5), garage(9)],
         upgrade(garage, Garages, fun() -> version(2), [car(Garage) || Garage <- Garages] end),
         told(3)
     end, [#{cars => 3, most => 3}, #{cars => 6, most => 6}, #{cars => 10, most => 10}]},
    {"A car arrives right before the new code is loaded",
     fun() ->
         version(1),
         Garage = garage(2),
         upgrade(garage, [Garage], fun() -> car(Garage), version(2) end),
         told(1),
         gen_server:call(Garage, leaves)
     end, #{cars => 2, most => 3}},
    {"A lift, whose state is something else",
     fun() ->
         load(lift, lift(1)),
         {ok, Lift} = gen_server:start(lift, 4, []),
         [Same] = upgrade(lift, [Lift], fun() -> load(lift, lift(2)) end),
         gen_server:call(Same, up)
     end, {at, 5, [4]}}
].

garage(Cars) -> {ok, Pid} = gen_server:start(garage, Cars, []), Pid.

%% A car arrives, and waits for its answer. This returns when everybody has done what they can do for now.
car(Garage) ->
    Me = self(),
    spawn(fun() -> Me ! {told, try gen_server:call(Garage, arrives) catch exit:_ -> no_answer end} end),
    calm().
told(N) -> lists:sort([receive {told, Answer} -> Answer end || _ <- lists:seq(1, N)]).

%% ---------------------------------------------------------------- the versions

version(N) -> load(garage, garage_code(N)).

garage_code(1) -> "
-module(garage).
-export([init/1, handle_call/3, handle_cast/2]).
init(Cars) -> {ok, Cars}.
handle_call(arrives, _, Cars) -> {reply, Cars + 1, Cars + 1};
handle_call(leaves, _, Cars) -> {reply, Cars - 1, Cars - 1}.
handle_cast(_, Cars) -> {noreply, Cars}.
";
garage_code(2) -> "
-module(garage).
-export([init/1, handle_call/3, handle_cast/2, code_change/3]).
init(Cars) -> {ok, #{cars => Cars, most => Cars}}.
handle_call(arrives, _, #{cars := Cars, most := Most}) ->
    State = #{cars => Cars + 1, most => max(Cars + 1, Most)},
    {reply, State, State};
handle_call(leaves, _, State = #{cars := Cars}) ->
    {reply, State#{cars := Cars - 1}, State#{cars := Cars - 1}}.
handle_cast(_, State) -> {noreply, State}.
code_change(_OldVersion, Cars, _) -> {ok, #{cars => Cars, most => Cars}}.
".

%% A lift that remembers where it has been, since version 2.
lift(1) -> "
-module(lift).
-export([init/1, handle_call/3, handle_cast/2]).
init(Floor) -> {ok, Floor}.
handle_call(up, _, Floor) -> {reply, {at, Floor + 1}, Floor + 1}.
handle_cast(_, Floor) -> {noreply, Floor}.
";
lift(2) -> "
-module(lift).
-export([init/1, handle_call/3, handle_cast/2, code_change/3]).
init(Floor) -> {ok, {Floor, []}}.
handle_call(up, _, {Floor, Before}) ->
    {reply, {at, Floor + 1, [Floor | Before]}, {Floor + 1, [Floor | Before]}}.
handle_cast(_, State) -> {noreply, State}.
code_change(_OldVersion, Floor, _) -> {ok, {Floor, []}}.
".

load(Module, Source) ->
    {ok, Module, Code} = compile:forms(forms(Source, 1), []),
    code:purge(Module),
    {module, Module} = code:load_binary(Module, atom_to_list(Module), Code),
    ok.

forms(Text, Line) ->
    case erl_scan:tokens([], Text, Line) of
        {done, {ok, Tokens, Next}, Rest} ->
            {ok, Form} = erl_parse:parse_form(Tokens),
            [Form | forms(Rest, Next)];
        _ -> []
    end.
