%% Notes and coins: the same small service. One request per line:
%%   join NAME PASSWORD   login NAME PASSWORD   read ID   write ID READERS TEXT   pay NAME COINS   block NAME
-module(server).
-behaviour(gen_server).
-export([start_link/0, ask/2, total/0, balance/1]).
-export([init/1, handle_call/3, handle_cast/2]).

start_link() -> gen_server:start_link({local, server}, ?MODULE, [], []).
ask(Client, Line) -> gen_server:call(server, {line, Client, Line}).
total() -> lists:sum(maps:values(maps:get(coins, sys:get_state(server)))).
balance(Name) -> maps:get(Name, maps:get(coins, sys:get_state(server)), none).

init([]) ->
    {ok, #{people => #{"ann" => #{password => "tulip", level => 1}, "bob" => #{password => "rose", level => 1},
                       "root" => #{password => "orchid", level => 9}},
           coins => #{"ann" => 50, "bob" => 20, "root" => 1000},
           notes => #{1 => {"ann", [], "the key is under the mat"}}}}.

handle_cast(_, State) -> {noreply, State}.
handle_call({line, Client, Line}, _, State) ->
    [Command | Words] = string:lexemes(Line, " "),
    {Answer, NewState} = request(list_to_atom(Command), Words, Client, State),
    {reply, Answer, NewState}.

request(join, [Name, Password], _, #{people := People, coins := Coins} = S) when not is_map_key(Name, People) ->
    {{welcome, Name}, S#{people := People#{Name => #{password => Password}}, coins := Coins#{Name => 0}}};
request(login, [Name, Password], _, #{people := People} = S) ->
    case People of
        #{Name := #{password := Password}} -> {{welcome, Name}, S};
        _ -> {no, S}
    end;
request(read, [Id], Client, #{notes := Notes} = S) ->
    {Owner, Readers, Text} = map_get(list_to_integer(Id), Notes),
    case Client =:= Owner orelse lists:member(Client, Readers) orelse level(Client, S) >= 5 of
        true -> {Text, S};
        false -> {no, S}
    end;
request(pay, [To, Word], Client, #{coins := Coins} = S) ->
    N = list_to_integer(Word),
    case refused(Client, N, Coins) of
        true -> {no, S};
        false -> {{paid, To, N}, S#{coins := add(To, N, add(Client, -N, Coins))}}
    end;
request(_, _, _, S) -> {what, S}.

level(Name, #{people := People}) -> maps:get(level, maps:get(Name, People, #{}), undefined).

%% Nobody pays more than they have, or less than 1.
refused(Client, N, Coins) when N < 1; N > map_get(Client, Coins) -> true;
refused(_, _, _) -> false.

add(Name, N, Coins) -> maps:update_with(Name, fun(Old) -> Old + N end, N, Coins).
