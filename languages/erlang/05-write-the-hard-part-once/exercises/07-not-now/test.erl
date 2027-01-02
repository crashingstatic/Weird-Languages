-module(test).
-export([questions/0]).
-import(not_now, [start/0, tell/2, inside/1]).
-import(lab, [within/2]).

questions() -> [
    {"One after the other", fun() -> after_all([unlock, open, {enter, ann}, {enter, bob}]) end, [ann, bob]},
    {"Nobody has unlocked it", fun() -> after_all([{enter, ann}]) end, []},
    {"Ann is early", fun() -> after_all([{enter, ann}, unlock, open]) end, [ann]},
    {"Two are early, and one isn't",
     fun() -> after_all([{enter, ann}, unlock, {enter, bob}, open, {enter, cat}]) end, [ann, bob, cat]},
    {"It's closed again",
     fun() -> after_all([unlock, open, {enter, ann}, close, {enter, bob}]) end, [ann]},
    {"And opened again",
     fun() -> after_all([unlock, open, {enter, ann}, close, {enter, bob}, lock, unlock, open]) end, [ann, bob]},
    {"Everything comes in the wrong order", fun() -> after_all([{enter, ann}, open, unlock]) end, [ann]},
    {"Two evenings, and the second one's unlock comes too early",
     fun() -> after_all([unlock, unlock, open, {enter, ann}, close, lock, open, {enter, bob}]) end, [ann, bob]},
    {"The second evening comes first, backward",
     fun() -> after_all([{enter, bob}, open, open, unlock, {enter, ann}, close, {enter, cat}]) end, [bob, ann, cat]}
].

%% Who's inside after these events?
after_all(Events) ->
    Door = start(),
    [ok = tell(Door, Event) || Event <- Events],
    within(1000, fun() -> inside(Door) end).
