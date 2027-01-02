-module(test).
-export([questions/0]).
-import(clock, [start/0, now/1, remind/3, cancel/2]).
-import(lab, [within/2]).

questions() -> [
    {"Tea in 10 milliseconds",
     fun() -> C = start(), remind(C, 10, tea), pass(C, 50), receive tea -> ready end end, ready},
    {"No tea after all",
     fun() -> C = start(), Tea = remind(C, 20, tea), cancel(C, Tea), pass(C, 50), mail() end, []},
    {"What a clock shows, and what it shows an hour later",
     fun() -> C = start(), Before = now(C), pass(C, 3600000), {Before, now(C)} end, {0, 3600000}},
    {"Who is reminded first, when two hours pass?",
     fun() ->
         C = start(),
         remind(C, 3600000, an_hour),
         remind(C, 60000, a_minute),
         remind(C, 5400000, an_hour_and_a_half),
         pass(C, 7200000),
         mail()
     end, [a_minute, an_hour, an_hour_and_a_half]},
    {"A millisecond before the hour, and then the last one",
     fun() ->
         C = start(),
         remind(C, 3600000, an_hour),
         pass(C, 3599999),
         Before = mail(),
         pass(C, 1),
         {Before, mail()}
     end, {[], [an_hour]}},
    {"The clock already shows one hour. Remind me in another one",
     fun() ->
         C = start(),
         pass(C, 3600000),
         remind(C, 3600000, an_hour),
         pass(C, 1800000),
         Halfway = mail(),
         pass(C, 1800000),
         {Halfway, mail()}
     end, {[], [an_hour]}},
    {"Nobody is reminded twice",
     fun() -> C = start(), remind(C, 60000, a_minute), pass(C, 60000), pass(C, 3600000), mail() end, [a_minute]},
    {"Three reminders for the same moment",
     fun() -> C = start(), [remind(C, 60000, M) || M <- [third, first, second]], pass(C, 60000), mail() end,
     [third, first, second]},
    {"Two reminders that look the same. One is canceled",
     fun() ->
         C = start(),
         remind(C, 3600000, clean_up),
         Second = remind(C, 7200000, clean_up),
         cancel(C, Second),
         pass(C, 3600000),
         First = mail(),
         pass(C, 3600000),
         {First, mail()}
     end, {[clean_up], []}},
    {"Canceled when it's too late",
     fun() ->
         C = start(),
         R = remind(C, 3600000, an_hour),
         pass(C, 3600000),
         {cancel(C, R), now(C), mail()}
     end, {ok, 3600000, [an_hour]}},
    {"Somebody else wants to be reminded. Who gets the message?",
     fun() ->
         C = start(),
         Ann = somebody_who_wants(fun() -> remind(C, 3600000, an_hour) end),
         remind(C, 3600000, me_too),
         pass(C, 3600000),
         {mail_of(Ann), mail()}
     end, {[an_hour], [me_too]}},
    {"1,000 clients, and a whole day",
     fun() ->
         C = start(),
         Clients = [somebody_who_wants(fun() -> remind(C, N * 60000, N) end) || N <- lists:seq(1, 1000)],
         pass(C, 86400000),
         length([got_it || {N, Client} <- lists:enumerate(Clients), mail_of(Client) =:= [N]])
     end, 1000}
].

%% Your pass, but after a second, nobody waits for it any longer.
pass(Clock, Ms) ->
    case within(1000, fun() -> clock:pass(Clock, Ms) end) of
        too_long -> error({pass, Ms, still_running_after_a_second});
        {crashed, Why} -> error(Why);
        Answer -> Answer
    end.

%% Everything that's in the mailbox now.
mail() -> receive Message -> [Message | mail()] after 0 -> [] end.

%% A process that calls Fun, and then waits until somebody asks for its mail.
somebody_who_wants(Fun) ->
    Me = self(),
    Pid = spawn(fun() ->
        Fun(),
        Me ! {ready, self()},
        receive {your_mail, From} -> From ! {mail, self(), mail()} end
    end),
    receive {ready, Pid} -> Pid end.

mail_of(Pid) -> Pid ! {your_mail, self()}, receive {mail, Pid, Mail} -> Mail end.
