:- module(capstone_eve, [pieces/2, can_make/2]).

% pieces(+Heard, -Pieces): what Eve can read, without the things that she can make from the rest.
%   Each piece is in the list once. The order doesn't matter.
% can_make(+Heard, ?Message): Eve can make Message.
% Neither fills in a hole.
%
% TASK: write pieces(Heard, Pieces) and can_make(Heard, Message). Your 04/10 is a good start.
