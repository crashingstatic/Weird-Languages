-module(test).
-export([questions/0]).
-import(watch_from_outside, [reached/2]).
-import(lab, [at_once/1, gate/0, open/1, wait/1]).

questions() -> [
    {"Somebody pays by card",
     fun() -> checkout(ok), reached(checkout, fun() -> checkout:pay(card, 250) end) end,
     {paid, [{ask_bank, 1}, {pay, 2}, {round_up, 1}]}},
    {"Somebody pays by card, and then somebody else with a voucher",
     fun() ->
         checkout(ok),
         [reached(checkout, fun() -> checkout:pay(How, 250) end) || How <- [card, voucher]]
     end, [{paid, [{ask_bank, 1}, {pay, 2}, {round_up, 1}]}, {paid, [{look_up, 1}, {pay, 2}]}]},
    {"The same two at the same time",
     fun() ->
         checkout(ok),
         [Ann, Ben, AnnPaid, BenPaid] = [gate(), gate(), gate(), gate()],
         %% Both have begun before either pays, and neither ends before both have paid.
         AnnPays = fun() ->
             open(Ann), wait(Ben), Answer = checkout:pay(card, 250), open(AnnPaid), wait(BenPaid), Answer
         end,
         BenPays = fun() ->
             open(Ben), wait(Ann), Answer = checkout:pay(voucher, 9), open(BenPaid), wait(AnnPaid), Answer
         end,
         at_once([fun() -> reached(checkout, AnnPays) end, fun() -> reached(checkout, BenPays) end])
     end, [{paid, [{ask_bank, 1}, {pay, 2}, {round_up, 1}]}, {paid, [{look_up, 1}, {pay, 2}]}]},
    {"The request starts a process, and waits for it",
     fun() -> checkout(ok), reached(checkout, fun() -> checkout:receipt(250) end) end,
     {"Paid: 300", [{print, 2}, {receipt, 1}, {round_up, 1}]}},
    {"Nobody has used Erlang's module calendar yet",
     fun() ->
         code:purge(calendar), code:delete(calendar), code:purge(calendar),
         reached(calendar, fun() -> calendar:is_leap_year(2000) end)
     end, {true, [{is_leap_year, 1}, {is_leap_year1, 1}]}},
    {"A request that uses nothing of it",
     fun() -> checkout(ok), reached(checkout, fun() -> hello end) end, {hello, []}},
    {"What's in the caller's mailbox afterward?",
     fun() ->
         checkout(ok),
         self() ! an_old_message,
         reached(checkout, fun() -> checkout:pay(card, 250) end),
         process_info(self(), messages)
     end, {messages, [an_old_message]}}
].

%% Loads the shop's module.
checkout(ok) ->
    {ok, checkout, Code} = compile:forms(forms("
-module(checkout).
-export([pay/2, receipt/1, print/2]).

pay(card, Amount) -> ask_bank(round_up(Amount));
pay(voucher, Amount) -> look_up(Amount).

ask_bank(Amount) when Amount > 0 -> paid.
look_up(Amount) when Amount > 0 -> paid.
round_up(Amount) -> (Amount + 99) div 100 * 100.

receipt(Amount) ->
    spawn(checkout, print, [self(), Amount]),
    receive {printed, Text} -> Text end.

print(Customer, Amount) ->
    Customer ! {printed, \"Paid: \" ++ integer_to_list(round_up(Amount))}.
", 1), []),
    code:purge(checkout),
    {module, checkout} = code:load_binary(checkout, "checkout", Code),
    ok.

forms(Text, Line) ->
    case erl_scan:tokens([], Text, Line) of
        {done, {ok, Tokens, Next}, Rest} ->
            {ok, Form} = erl_parse:parse_form(Tokens),
            [Form | forms(Rest, Next)];
        _ -> []
    end.
