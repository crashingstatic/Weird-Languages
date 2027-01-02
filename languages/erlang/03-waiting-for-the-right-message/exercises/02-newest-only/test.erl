-module(test).
-export([questions/0]).
-import(newest_only, [newest/1, next/0]).
-import(lab, [within/2]).

questions() -> [
    {"Three temperatures have arrived", fun() -> measured([20, 24, 21]), newest(19) end, 21},
    {"It's getting colder", fun() -> measured([18, 17]), newest(19) end, 17},
    {"Nothing new", fun() -> newest(19) end, 19},
    {"Ten seconds of temperatures",
     fun() -> measured(lists:seq(1, 1000)), {newest(0), newest(1000)} end, {1000, 1000}},
    {"Somebody has pressed the button. Who gets that message?",
     fun() ->
         measured([20]), self() ! {button, off}, measured([22]),
         {newest(19), still_in_the_mailbox()}
     end,
     {22, [{button, off}]}},
    {"next, when there are three",
     fun() -> measured([20, 24, 21]), {next(), still_in_the_mailbox()} end, {21, []}},
    {"next, when there's none yet", fun() -> measured_later(23), next() end, 23},
    {"3,000 pictures, each with one new temperature. Is a second enough?",
     fun() ->
         within(1000, fun() -> [begin measured([N]), newest(0) end || N <- lists:seq(1, 3000)], enough end)
     end, enough}
].

measured(Temperatures) -> [self() ! {temperature, T} || T <- Temperatures], ok.

measured_later(Temperature) ->
    Display = self(),
    spawn(fun() -> timer:sleep(50), Display ! {temperature, Temperature} end).

still_in_the_mailbox() -> {messages, Messages} = process_info(self(), messages), Messages.
