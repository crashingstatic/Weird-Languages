-module(test).
-export([questions/0]).
-import(pick_what_you_need, [build/1, next/0]).

questions() -> [
    {"Three parts",
     fun() -> arrive([{frame, 7, red}, {wheels, 7, 28}, {saddle, 7, leather}]), build(7) end,
     {bike, red, 28, leather}},
    {"The saddle comes first, and the frame last",
     fun() -> arrive([{saddle, 7, leather}, {wheels, 7, 28}, {frame, 7, red}]), build(7) end,
     {bike, red, 28, leather}},
    {"Parts for two orders, mixed",
     fun() ->
         arrive([{frame, 7, red}, {saddle, 8, gel}, {wheels, 8, 26}]),
         arrive([{saddle, 7, leather}, {frame, 8, blue}, {wheels, 7, 28}]),
         {build(8), build(7)}
     end, {{bike, blue, 26, gel}, {bike, red, 28, leather}}},
    {"The wheels aren't there yet",
     fun() ->
         arrive([{saddle, 7, leather}, {wheels, 8, 26}, {frame, 7, red}]),
         arrives_later({wheels, 7, 28}),
         build(7)
     end, {bike, red, 28, leather}},
    {"Whose frame comes first?",
     fun() ->
         arrive([{wheels, 7, 28}, {saddle, 7, leather}, {wheels, 8, 26}]),
         arrive([{frame, 8, blue}, {frame, 7, red}, {saddle, 8, gel}]),
         {next(), next()}
     end, {{8, {bike, blue, 26, gel}}, {7, {bike, red, 28, leather}}}},
    {"What's in the mailbox afterward?",
     fun() ->
         arrive([{letter, bob}, {saddle, 9, gel}, {frame, 7, red}]),
         arrive([{wheels, 9, 20}, {wheels, 7, 28}, {saddle, 7, leather}]),
         build(7),
         still_in_the_mailbox()
     end, [{letter, bob}, {saddle, 9, gel}, {wheels, 9, 20}]}
].

arrive(Parts) -> [self() ! Part || Part <- Parts], ok.

arrives_later(Part) ->
    Workshop = self(),
    spawn(fun() -> timer:sleep(50), Workshop ! Part end).

still_in_the_mailbox() -> {messages, Messages} = process_info(self(), messages), Messages.
