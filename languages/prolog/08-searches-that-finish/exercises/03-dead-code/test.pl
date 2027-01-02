:- use_module(exercise(08/03)).

question("Which functions in the shop may run?", live(shop, F), set(F, [main, show, pay, draw])).
question("Can the old parser run?", live(shop, parse_old), no).
question("Which functions in the shop are dead?", dead(shop, F),
         set(F, [parse_old, log_old, refund])).
question("Is main dead?", dead(shop, main), no).
question("Is anything dead in the editor?", dead(editor, _), no).
