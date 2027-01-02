-module(test).
-export([questions/0]).
-import(skip_the_comments, [strip/1]).

questions() -> [
    {"Nothing at all", fun() -> strip("") end, ""},
    {"No comment, but a division and a pointer", fun() -> strip("a / *b") end, "a / *b"},
    {"A comment", fun() -> strip("a /* b */ c") end, "a  c"},
    {"Two comments", fun() -> strip("/* one */x/* two */y") end, "xy"},
    {"Nothing in it", fun() -> strip("a/**/b") end, "ab"},
    {"More stars than necessary", fun() -> strip("/*** a ***/b") end, "b"},
    {"It isn't over yet", fun() -> strip("/*/ a */b") end, "b"},
    {"It ends at the first */", fun() -> strip("/* /* */ */") end, " */"}
].
