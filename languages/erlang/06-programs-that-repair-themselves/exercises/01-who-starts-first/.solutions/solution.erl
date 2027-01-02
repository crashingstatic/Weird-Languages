-module(who_starts_first).
-export([open/1, pay/1, close/1, init/1, door/1, music/1, store/1, till/1]).

open(Tell) -> supervisor:start_link(who_starts_first, Tell).
pay(Amount) -> ask(till, {pay, Amount}).
close(Shop) -> gen_server:stop(Shop).

%% The till needs the store, and the door needs the till. In the evening, it's the other way around: whoever
%% started last goes first. So everybody can rely on those before them, for as long as they live.
init(Tell) ->
    {ok, {#{strategy => one_for_one}, [
        child(store, Tell, 5000),
        child(till, Tell, 5000),
        child(door, Tell, 5000),
        child(music, Tell, brutal_kill)
    ]}}.

child(Name, Tell, Shutdown) ->
    #{id => Name, start => {who_starts_first, Name, [Tell]}, shutdown => Shutdown}.

%% ---------------------------------------------------------------- the four parts. Don't change them

door(Tell) ->
    part(door, Tell,
        fun() -> open = ask(till, are_you_open), 3 end,
        fun(Question, Inside) -> {Question, Inside} end,
        fun(Inside) -> [begin timer:sleep(50), ask(till, {pay, 5}) end || _ <- lists:seq(1, Inside)] end).

music(Tell) ->
    part(music, Tell,
        fun() -> song end,
        fun(Question, Song) -> {Question, Song} end,
        fun(_) -> timer:sleep(infinity) end).

store(Tell) ->
    part(store, Tell,
        fun() -> 1000 end,
        fun({add, Amount}, Total) -> {ok, Total + Amount};
           (total, Total) -> {Total, Total}
        end,
        fun(Total) -> Tell({in_the_books, Total}) end).

till(Tell) ->
    part(till, Tell,
        fun() -> Yesterday = ask(store, total), Tell({so_far, Yesterday}), 0 end,
        fun(are_you_open, Sum) -> {open, Sum};
           ({pay, Amount}, Sum) -> {ok, Sum + Amount}
        end,
        fun(Sum) -> ask(store, {add, Sum}) end).

%% Starts a part, and returns when it's ready. Begin returns its first state, Handle answers a question, and
%% Goodbye is what it does when the supervisor asks it to go.
part(Name, Tell, Begin, Handle, Goodbye) ->
    Supervisor = self(),
    Pid = spawn_link(fun() ->
        process_flag(trap_exit, true),
        State = Begin(),
        register(Name, self()),
        Tell({ready, Name}),
        Supervisor ! {ready, self()},
        part_loop(Supervisor, Handle, fun(Last) -> Goodbye(Last), Tell({gone, Name}) end, State)
    end),
    receive
        {ready, Pid} -> {ok, Pid};
        {'EXIT', Pid, Why} -> {error, Why}
    end.

part_loop(Supervisor, Handle, Goodbye, State) ->
    receive
        {ask, From, Ref, Question} ->
            {Answer, NewState} = Handle(Question, State),
            From ! {Ref, Answer},
            part_loop(Supervisor, Handle, Goodbye, NewState);
        {'EXIT', Supervisor, Why} ->
            Goodbye(State),
            exit(Why)
    end.

%% Asks the part with this name.
ask(Name, Question) ->
    Ref = make_ref(),
    Name ! {ask, self(), Ref, Question},
    receive {Ref, Answer} -> Answer end.
