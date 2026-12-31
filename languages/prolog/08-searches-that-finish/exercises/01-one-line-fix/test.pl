:- use_module(exercise(08/01)).

question("Where can you go from Paris?", reachable(paris, X), bag(X, [paris, lyon, milan, rome])).
question("From where can you get to Rome?", reachable(X, rome), bag(X, [paris, lyon, milan])).
question("Can you get from Rome to Paris?", reachable(rome, paris), no).
question("Can you get from Paris to Oslo?", reachable(paris, oslo), no).
question("Who's in Ann's group?", same_group(ann, X), bag(X, [ann, bob, cat])).
question("Is Ann in Dan's group?", same_group(dan, ann), no).
