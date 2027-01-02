:- use_module(exercise(04/07)).

question("What happens to Eve on port 443?", verdict(packet(eve, 443), A), set(A, [accept])).
question("What happens to Eve on port 80?", verdict(packet(eve, 80), A), set(A, [drop])).
question("Is Eve accepted on port 80?", verdict(packet(eve, 80), accept), no).
question("What happens to Bob on port 22?", verdict(packet(bob, 22), A), set(A, [drop])).
question("On which ports does Eve get in?", verdict(packet(eve, Port), accept), set(Port, [443])).
question("On which ports does Ann get in?", verdict(packet(ann, Port), accept),
         set(Port, [22, 80, 443])).
question("What gets in?", verdict(packet(From, Port), accept),
         set(From-Port, [ann-22, ann-80, ann-443, bob-80, bob-443, eve-443])).
question("What is dropped?", verdict(packet(From, Port), drop),
         set(From-Port, [bob-22, eve-22, eve-80])).
