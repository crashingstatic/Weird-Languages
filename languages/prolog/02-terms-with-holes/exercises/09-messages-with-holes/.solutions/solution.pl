:- module(a02_messages_with_holes, [alice/4, bob/3, accepts/2, reply/3]).

% Each script is one player's view. PartnersNonce is a hole when Alice starts. It's filled by
% whatever arrives in step 2, and step 3 sends the same thing back.
alice(Me, Partner, MyNonce,
      [ send(enc(pair(MyNonce, Me), pk(Partner))),
        recv(enc(pair(MyNonce, PartnersNonce), pk(Me))),
        send(enc(PartnersNonce, pk(Partner))) ]).

% Bob learns who is calling from the first message. He has to believe it.
bob(Me, MyNonce,
    [ recv(enc(pair(PartnersNonce, Partner), pk(Me))),
      send(enc(pair(PartnersNonce, MyNonce), pk(Partner))),
      recv(enc(MyNonce, pk(Me))) ]).

accepts([recv(Message)|_], Message).

reply([recv(Message), send(Reply)|_], Message, Reply).
