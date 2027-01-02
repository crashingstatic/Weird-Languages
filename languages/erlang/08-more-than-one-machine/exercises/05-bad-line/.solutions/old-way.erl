-module(bad_line).
-export([sender/1, tick/1, heard/2, receiver/0, arrived/2]).

%% Send one, wait until it's confirmed, and send the next. If nothing comes back for a while, send it again.
sender(Messages) -> {0, Messages}.

tick({_, []} = Sender) -> {[], Sender};
tick({0, [Message | _] = Messages}) -> {[{message, Message}], {30, Messages}};
tick({Wait, Messages}) -> {[], {Wait - 1, Messages}}.

heard(ok, {_, [_ | Messages]}) -> {0, Messages};
heard(ok, Sender) -> Sender.

receiver() -> nothing.

arrived({message, Message}, Receiver) -> {[Message], [ok], Receiver}.
