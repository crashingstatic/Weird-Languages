-module(crawl).
-export([crawl/3]).

%% crawl(Work, Items, N): the results of all items, and of all items that came out of them.
%% Up to N are worked on at the same time. Work(Item) is {Result, MoreItems}.
