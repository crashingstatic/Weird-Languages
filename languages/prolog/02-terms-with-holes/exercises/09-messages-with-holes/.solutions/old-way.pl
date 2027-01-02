:- module(a02_messages_with_holes, [alice/4, bob/3, accepts/2, reply/3]).

% The old way: write down the conversation as it's meant to go, and compare with that.
alice(Me, Partner, MyNonce,
      [ send(enc(pair(MyNonce, Me), pk(Partner))),
        recv(enc(pair(MyNonce, nb), pk(Me))),
        send(enc(nb, pk(Partner))) ]).

bob(Me, MyNonce,
    [ recv(enc(pair(na, alice), pk(Me))),
      send(enc(pair(na, MyNonce), pk(alice))),
      recv(enc(MyNonce, pk(Me))) ]).

accepts([recv(Expected)|_], Message) :- Message == Expected.

reply([recv(Expected), send(Reply)|_], Message, Reply) :- Message == Expected.
