-module(test).
-export([questions/0]).
-import(whole_deadline, [read/2]).
-import(clock, [pass/2]).
-import(lab, [frozen/2, wait_until/1]).

questions() -> [
    {"A whole request is there",
     fun() -> lines(self(), ["GET / HTTP/1.1", "Host: example.org", ""]), read(clock:start(), 10000) end,
     {ok, ["GET / HTTP/1.1", "Host: example.org"]}},
    {"Two requests, one after the other",
     fun() ->
         C = clock:start(),
         lines(self(), ["GET /a", "", "GET /b", ""]),
         {read(C, 10000), read(C, 10000)}
     end, {{ok, ["GET /a"]}, {ok, ["GET /b"]}}},
    {"Nothing comes for 10 seconds",
     fun() -> C = clock:start(), R = reader(C, 10000), seconds_pass(10, C, R), result(R) end, too_late},
    {"The last line comes after 9 seconds",
     fun() ->
         C = clock:start(),
         R = reader(C, 10000),
         lines(R, ["GET /"]),
         seconds_pass(9, C, R),
         lines(R, [""]),
         result(R)
     end, {ok, ["GET /"]}},
    {"One line every 9 seconds",
     fun() ->
         C = clock:start(),
         R = reader(C, 10000),
         lines(R, ["GET /"]),
         seconds_pass(9, C, R),
         lines(R, ["Host: example.org"]),
         seconds_pass(9, C, R),
         result(R)
     end, too_late},
    {"12 seconds after the first request, there's another",
     fun() ->
         C = clock:start(),
         lines(self(), ["GET /a", ""]),
         First = read(C, 10000),
         pass(C, 12000),
         lines(self(), ["GET /b", ""]),
         {First, read(C, 10000)}
     end, {{ok, ["GET /a"]}, {ok, ["GET /b"]}}},
    {"An hour after the request, what's in the mailbox?",
     fun() ->
         C = clock:start(),
         lines(self(), ["GET /", ""]),
         {ok, _} = read(C, 10000),
         pass(C, 3600000),
         still_in_the_mailbox()
     end, []},
    {"The last line has come, and then the time is over, before the process could look. What's left?",
     fun() ->
         C = clock:start(),
         R = reader(C, 10000),
         lines(R, ["GET /"]),
         seconds_pass(9, C, R),
         frozen(R, fun() -> lines(R, [""]), pass(C, 1000) end),
         {result(R), left_in_its_mailbox(R)}
     end, {{ok, ["GET /"]}, []}}
].

lines(Pid, Lines) -> [Pid ! {line, Line} || Line <- Lines], ok.

%% A process that reads one request, and tells us the result.
reader(Clock, Ms) ->
    Me = self(),
    Reader = spawn(fun() -> Me ! {result, self(), read(Clock, Ms)}, receive {the_end, Me} -> ok end end),
    Reader.

result(Reader) -> receive {result, Reader, Result} -> Result after 2000 -> still_reading end.

%% Lets time pass, but only when the reader has read everything and waits for more.
seconds_pass(Seconds, Clock, Reader) ->
    wait_until(fun() -> lists:all(fun(_) -> waits(Reader) andalso waits(Clock) end, lists:seq(1, 20)) end),
    pass(Clock, Seconds * 1000).

waits(Pid) -> process_info(Pid, [status, message_queue_len]) =:= [{status, waiting}, {message_queue_len, 0}].

still_in_the_mailbox() -> {messages, Messages} = process_info(self(), messages), Messages.
left_in_its_mailbox(Pid) -> {messages, Messages} = process_info(Pid, messages), Messages.
