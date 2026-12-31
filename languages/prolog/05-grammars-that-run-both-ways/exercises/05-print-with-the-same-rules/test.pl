:- use_module(exercise(05/05)).

question("What's in name=ann?", phrase(query(Ps), `name=ann`), list(Ps, [[`name`=`ann`]])).
question("What's in name=ann&city=rome?", phrase(query(Ps), `name=ann&city=rome`),
         list(Ps, [[`name`=`ann`, `city`=`rome`]])).
question("What's in a=&=b?", phrase(query(Ps), `a=&=b`), list(Ps, [[`a`=``, ``=`b`]])).
question("Is name a query?", phrase(query(_), `name`), no).
question("Is a=b=c a query?", phrase(query(_), `a=b=c`), no).
question("How do you write name = ann?", phrase(query([`name`=`ann`]), Text),
         list(Text, [`name=ann`])).
question("How do you write three pairs?", phrase(query([`a`=`1`, `b`=``, `c`=`33`]), Text),
         list(Text, [`a=1&b=&c=33`])).
question("Can a value contain an &?", phrase(query([`a`=`1&2`]), _), no).
question("Which value is missing?", phrase(query([`a`=Value, `b`=`2`]), `a=10&b=2`),
         list(Value, [`10`])).
