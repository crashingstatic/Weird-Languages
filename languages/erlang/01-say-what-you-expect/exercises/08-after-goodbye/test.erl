-module(test).
-export([questions/0]).
-import(after_goodbye, [said/1]).

questions() -> [
    {"Nothing has happened yet", fun() -> said([]) end, []},
    {"A short visit", fun() -> said([{hello, ann}, {join, kitchen}, {say, "hi"}, leave, bye]) end, [{ann, kitchen, "hi"}]},
    {"Two rooms, and still there",
     fun() -> said([{hello, ann}, {join, kitchen}, {say, "hi"}, {say, "anyone?"}, leave, {join, garden}, {say, "ah"}]) end,
     [{ann, kitchen, "hi"}, {ann, kitchen, "anyone?"}, {ann, garden, "ah"}]},
    {"Leaving without a word", fun() -> said([{hello, ann}, bye]) end, []},
    {"Without a hello", fun() -> said([{join, kitchen}]) end, {crash, {join, kitchen}}},
    {"Talking in the lobby", fun() -> said([{hello, ann}, {say, "hi"}]) end, {crash, {say, "hi"}}},
    {"Talking after leaving the room",
     fun() -> said([{hello, ann}, {join, kitchen}, leave, {say, "hi"}]) end, {crash, {say, "hi"}}},
    {"In two rooms at once",
     fun() -> said([{hello, ann}, {join, kitchen}, {join, garden}]) end, {crash, {join, garden}}},
    {"Ann changes her name", fun() -> said([{hello, ann}, {hello, eve}]) end, {crash, {hello, eve}}},
    {"Goodbye, without a hello", fun() -> said([bye]) end, {crash, bye}},
    {"Goodbye, twice", fun() -> said([{hello, ann}, bye, bye]) end, {crash, bye}},
    {"Talking after goodbye",
     fun() -> said([{hello, ann}, {join, kitchen}, bye, {say, "hi"}]) end, {crash, {say, "hi"}}},
    {"Hello, after goodbye", fun() -> said([{hello, ann}, bye, {hello, eve}]) end, {crash, {hello, eve}}}
].
