-module(after_goodbye).
-export([said/1]).

%% Remember what has happened in a few fields, and check them for each event.
said(Events) ->
    #{said := Said} = lists:foldl(fun event/2, #{name => none, room => none, closed => false, said => []}, Events),
    lists:reverse(Said).

event({hello, Name}, #{name := none} = V) -> V#{name := Name};
event({join, Room}, #{name := Name, room := none, closed := false} = V) when Name =/= none -> V#{room := Room};
event({say, Text}, #{name := Name, room := Room, closed := false, said := Said} = V) when Room =/= none ->
    V#{said := [{Name, Room, Text} | Said]};
event(leave, #{room := Room, closed := false} = V) when Room =/= none -> V#{room := none};
event(bye, #{name := Name, closed := false} = V) when Name =/= none -> V#{name := none, room := none, closed := true}.
