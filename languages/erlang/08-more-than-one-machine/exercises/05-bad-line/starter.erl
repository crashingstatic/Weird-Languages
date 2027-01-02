-module(bad_line).
-export([sender/1, tick/1, heard/2, receiver/0, arrived/2]).

%% A sender that has to deliver these messages.
sender(Messages) -> ?___.

%% Time goes by. {[Packet], Sender}: what to put on the line now.
tick(Sender) -> ?___.

%% A packet came back. Returns the sender.
heard(Packet, Sender) -> ?___.

%% A receiver that hasn't heard anything.
receiver() -> ?___.

%% {[Message], [Packet], Receiver}: what can be handed out now, and what to send back.
arrived(Packet, Receiver) -> ?___.
