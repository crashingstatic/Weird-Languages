:- module(a02_messages_with_holes, [alice/4, bob/3, accepts/2, reply/3]).

% TASK: write alice(Me, Partner, MyNonce, Steps) and bob(Me, MyNonce, Steps), with a hole for
% everything that this player can't know. Then accepts(Steps, Message) and
% reply(Steps, Message, Reply).
