-module(test).
-export([questions/0]).
-import(missing_or_broken, [find/2]).

questions() -> [
    {"It's there", fun() -> find(port, [{port, 8080}, {host, "localhost"}]) end, {ok, 8080}},
    {"It's further back", fun() -> find(host, [{port, 8080}, {host, "localhost"}]) end, {ok, "localhost"}},
    {"It's optional, and not there", fun() -> find(color, [{port, 8080}, {host, "localhost"}]) end, missing},
    {"No settings", fun() -> find(port, []) end, missing},
    {"It's there twice", fun() -> find(port, [{port, 8080}, {port, 9090}]) end, {ok, 8080}},
    {"An odd value, but it's there", fun() -> find(color, [{color, missing}]) end, {ok, missing}},
    {"The disk failed, and there's an error instead of the settings",
     fun() -> find(password, {error, disk_failure}) end, {crash, {error, disk_failure}}},
    {"One of the settings is damaged. Is the password really missing?",
     fun() -> find(password, [{port, 8080}, {'passw#', "s3cret", 0}]) end, {crash, {'passw#', "s3cret", 0}}},
    {"The list ends in the middle",
     fun() -> find(password, [{port, 8080} | cut_off]) end, {crash, cut_off}}
].
