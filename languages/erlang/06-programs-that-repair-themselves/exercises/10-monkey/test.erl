-module(test).
-export([questions/0]).
-import(monkey, [test/1]).
-import(lab, [calm/0]).

questions() -> [
    {"Ann pays Bob, and everything is written at once", fun() -> test(one_write()) end, holds},
    {"Ann pays Bob, and first one of them is written, and then the other",
     fun() -> test(two_writes()) end, {broken, 3}},
    {"Ann pays Bob, and nobody else may, as long as there's a lock",
     fun() -> test(with_a_lock()) end, {broken, 2}},
    {"A shop says ok, and writes the order down", fun() -> test(ok_first()) end, {broken, 2}},
    {"A shop writes the order down, and says ok. Without an ok, the customer asks again",
     fun() -> test(ok_later()) end, {broken, 2}},
    {"The same, but each order has a number", fun() -> test(with_a_number()) end, holds},
    {"A hundred steps, and only one is dangerous", fun() -> test(minefield(73)) end, {broken, 73}},
    {"Two processes take turns, and only one of them can be replaced",
     fun() -> test(two_take_turns()) end, {broken, 2}},
    {"If somebody dies, the whole system crashes", fun() -> test(fragile()) end, {broken, 1}},
    {"It's broken, although nobody has killed anybody", fun() -> test(fun(_) -> false end) end, {broken, 0}},
    {"It doesn't make any steps", fun() -> test(fun(_) -> true end) end, holds},
    {"How many processes are left when the monkey has found out about the lock?",
     fun() -> test(with_a_lock()), calm(), length([Pid || Pid <- processes(), Pid > self()]) end, 0}
].

%% ---------------------------------------------------------------- Ann has 100, and pays 10 to Bob, once

one_write() -> fun(Step) ->
    Disk = disk(#{ann => 100, bob => 0, paid => false}),
    until_it_works(fun() ->
        Step(),
        #{ann := Ann, bob := Bob, paid := Paid} = read(Disk),
        Step(),
        Paid orelse write(Disk, #{ann => Ann - 10, bob => Bob + 10, paid => true}),
        Step()
    end),
    read(Disk) =:= #{ann => 90, bob => 10, paid => true}
end.

two_writes() -> fun(Step) ->
    Disk = disk(#{ann => 100, bob => 0, paid => false}),
    until_it_works(fun() ->
        Step(),
        #{ann := Ann, bob := Bob, paid := Paid} = read(Disk),
        Step(),
        Paid orelse begin
            write(Disk, #{ann => Ann - 10}),
            Step(),
            write(Disk, #{bob => Bob + 10, paid => true})
        end,
        Step()
    end),
    read(Disk) =:= #{ann => 90, bob => 10, paid => true}
end.

with_a_lock() -> fun(Step) ->
    Disk = disk(#{ann => 100, bob => 0, paid => false, locked => false}),
    until_it_works(fun() ->
        Step(),
        wait_for_the_lock(Disk),
        Step(),
        #{ann := Ann, bob := Bob, paid := Paid} = read(Disk),
        Paid orelse write(Disk, #{ann => Ann - 10, bob => Bob + 10, paid => true}),
        Step(),
        write(Disk, #{locked => false}),
        Step()
    end),
    read(Disk) =:= #{ann => 90, bob => 10, paid => true, locked => false}
end.
wait_for_the_lock(Disk) ->
    case read(Disk) of
        #{locked := false} -> write(Disk, #{locked => true});
        #{locked := true} -> timer:sleep(1), wait_for_the_lock(Disk)
    end.

%% ---------------------------------------------------------------- a customer orders bread, once

ok_first() -> fun(Step) ->
    Disk = disk(#{orders => []}),
    Shop = shop(fun(Order, Ok) -> Step(), Ok(), Step(), add_order(Disk, Order), Step() end),
    order(Shop, bread),
    close(Shop),
    read(Disk) =:= #{orders => [bread]}
end.

ok_later() -> fun(Step) ->
    Disk = disk(#{orders => []}),
    Shop = shop(fun(Order, Ok) -> Step(), add_order(Disk, Order), Step(), Ok(), Step() end),
    order(Shop, bread),
    close(Shop),
    read(Disk) =:= #{orders => [bread]}
end.

with_a_number() -> fun(Step) ->
    Disk = disk(#{orders => []}),
    Shop = shop(fun(Order, Ok) ->
        Step(),
        lists:member(Order, map_get(orders, read(Disk))) orelse add_order(Disk, Order),
        Step(),
        Ok(),
        Step()
    end),
    order(Shop, {1, bread}),
    order(Shop, {2, bread}),
    close(Shop),
    read(Disk) =:= #{orders => [{1, bread}, {2, bread}]}
end.

add_order(Disk, Order) -> #{orders := Orders} = read(Disk), write(Disk, #{orders => Orders ++ [Order]}).

%% ---------------------------------------------------------------- others

minefield(Mine) -> fun(Step) ->
    Walker = self(),
    {_, Ref} = spawn_monitor(fun() -> [begin Step(), Walker ! {passed, N} end || N <- lists:seq(1, 100)] end),
    receive {'DOWN', Ref, process, _, _} -> ok end,
    length(lists:takewhile(fun(N) -> receive {passed, N} -> true after 0 -> false end end, lists:seq(1, 100)))
        =/= Mine - 1
end.

two_take_turns() -> fun(Step) ->
    until_it_works(Step),
    {_, Ref} = spawn_monitor(fun() -> Step(), exit(done) end),
    Why = receive {'DOWN', Ref, process, _, Reason} -> Reason end,
    until_it_works(Step),
    Why =:= done
end.

fragile() -> fun(Step) ->
    {_, Ref} = spawn_monitor(Step),
    receive {'DOWN', Ref, process, _, Why} -> normal = Why end,
    true
end.

%% ---------------------------------------------------------------- what they're made of

%% A disk. Each write is done completely, or not at all, and nobody kills it.
disk(Content) -> spawn_link(fun() -> disk_loop(Content) end).
disk_loop(Content) ->
    receive
        {From, read} -> From ! {self(), Content}, disk_loop(Content);
        {From, {write, New}} -> From ! {self(), ok}, disk_loop(maps:merge(Content, New))
    end.
read(Disk) -> Disk ! {self(), read}, receive {Disk, Content} -> Content end.
write(Disk, New) -> Disk ! {self(), {write, New}}, receive {Disk, ok} -> ok end.

%% Runs Fun in a process of its own, and again, as long as somebody kills it.
until_it_works(Fun) ->
    {_, Ref} = spawn_monitor(Fun),
    receive
        {'DOWN', Ref, process, _, killed} -> until_it_works(Fun);
        {'DOWN', Ref, process, _, _} -> ok
    end.

%% A shop is a process that takes orders: it calls Take(Order, Ok). If it's killed, there's a new one.
shop(Take) -> spawn_link(fun() -> process_flag(trap_exit, true), shop_owner(Take, new_shop(Take)) end).
shop_owner(Take, Shop) ->
    receive
        {From, who_is_there} -> From ! {self(), Shop}, shop_owner(Take, Shop);
        {'EXIT', Shop, killed} -> shop_owner(Take, new_shop(Take));
        {'EXIT', _, _} -> closed
    end.
new_shop(Take) -> spawn_link(fun() -> open_shop(Take) end).
open_shop(Take) ->
    receive
        {From, close} -> From ! {self(), ok};
        {From, {order, Order}} -> Take(Order, fun() -> From ! {self(), ok} end), open_shop(Take)
    end.

%% A customer says what they want until somebody says ok.
order(Owner, Order) -> say(Owner, {order, Order}).
close(Owner) -> say(Owner, close).
say(Owner, What) ->
    Owner ! {self(), who_is_there},
    Shop = receive {Owner, Pid} -> Pid end,
    Ref = monitor(process, Shop),
    Shop ! {self(), What},
    receive
        {Shop, ok} -> demonitor(Ref, [flush]), ok;
        {'DOWN', Ref, process, _, _} -> say(Owner, What)
    end.
