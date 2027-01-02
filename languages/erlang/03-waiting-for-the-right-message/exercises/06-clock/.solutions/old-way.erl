-module(clock).
-export([start/0, now/1, remind/3, cancel/2, pass/2]).

%% A thin layer over the timers that the system already has. Tests use short times.
start() -> {clock, erlang:monotonic_time(millisecond)}.

now({clock, Start}) -> erlang:monotonic_time(millisecond) - Start.

remind({clock, _}, Ms, Message) -> erlang:send_after(Ms, self(), Message).

cancel({clock, _}, Timer) -> erlang:cancel_timer(Timer), ok.

pass({clock, _}, Ms) -> timer:sleep(Ms).
