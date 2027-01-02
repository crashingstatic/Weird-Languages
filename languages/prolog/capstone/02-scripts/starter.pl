:- module(capstone_scripts, [script/3]).

% script(+Steps, +Player, -Script): Player is 'A', 'B' or 'S'. Script is
%   script(Run, role(Run, Player, Names, Events))
% with a hole for Run. Names is a list of Name=Value, for everything that this player knows in the
% end. Each event is event(Run, T, send(Message)) or event(Run, T, recv(Message)).
%
% TASK: write script(Steps, Player, Script).
