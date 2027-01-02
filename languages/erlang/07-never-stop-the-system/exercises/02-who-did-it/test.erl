-module(test).
-export([questions/0]).
-import(who_did_it, [culprits/1]).

questions() -> [
    {"A minute without a 0",
     fun() -> Shop = open_shop(), culprits(fun() -> a_good_minute(Shop) end) end, []},
    {"A minute with a 0",
     fun() -> Shop = open_shop(), culprits(fun() -> a_good_minute(Shop), gum_gets_cheap(Shop) end) end,
     [{shop_import, read_line, 2}]},
    {"Another minute, and another 0",
     fun() -> Shop = open_shop(), culprits(fun() -> tea_gets_cheap(Shop), a_good_minute(Shop) end) end,
     [{shop_rivals, follow, 2}]},
    {"A bad minute, with the same thing three times",
     fun() ->
         Shop = open_shop(),
         culprits(fun() -> [gum_gets_cheap(Shop) || _ <- [1, 2, 3]], tea_gets_cheap(Shop) end)
     end, [{shop_import, read_line, 2}, {shop_rivals, follow, 2}]}
].

%% A process for each of the three modules. They're there before anybody begins to watch.
open_shop() ->
    [load(Source) || Source <- [prices(), sale(), import(), rivals()]],
    #{Name => spawn(fun worker/0) || Name <- [sale, import, rivals]}.
worker() -> receive {do, Fun, From} -> Fun(), From ! {did_it, self()}, worker() end.
does(Shop, Name, Fun) -> #{Name := Pid} = Shop, Pid ! {do, Fun, self()}, receive {did_it, Pid} -> ok end.

a_good_minute(Shop) ->
    does(Shop, sale, fun() -> [shop_sale:reduce(Item, 50, 10) || Item <- lists:seq(1, 100)] end),
    does(Shop, import, fun() -> [shop_import:read_line(Item, 250) || Item <- lists:seq(1, 100)] end),
    does(Shop, rivals, fun() -> [shop_rivals:follow(Item, 7) || Item <- lists:seq(1, 100)] end).
gum_gets_cheap(Shop) -> does(Shop, import, fun() -> shop_import:read_line(gum, 99) end).
tea_gets_cheap(Shop) -> does(Shop, rivals, fun() -> shop_rivals:follow(tea, 1) end).

%% ---------------------------------------------------------------- the shop's modules

prices() -> "
-module(shop_prices).
-export([set/2]).
set(Item, Price) -> put(Item, Price), ok.
".

sale() -> "
-module(shop_sale).
-export([reduce/3]).
reduce(Item, Price, Percent) -> ok = shop_prices:set(Item, Price * (100 - Percent) div 100), {cheaper, Item}.
".

import() -> "
-module(shop_import).
-export([read_line/2]).
read_line(Item, Cents) -> ok = shop_prices:set(Item, Cents div 100), {read, Item}.
".

rivals() -> "
-module(shop_rivals).
-export([follow/2]).
follow(Item, TheirPrice) -> ok = shop_prices:set(Item, TheirPrice - 1), {follows, Item}.
".

load(Source) ->
    {ok, Module, Code} = compile:forms(forms(Source, 1), []),
    code:purge(Module),
    {module, Module} = code:load_binary(Module, "shop", Code).

forms(Text, Line) ->
    case erl_scan:tokens([], Text, Line) of
        {done, {ok, Tokens, Next}, Rest} ->
            {ok, Form} = erl_parse:parse_form(Tokens),
            [Form | forms(Rest, Next)];
        _ -> []
    end.
