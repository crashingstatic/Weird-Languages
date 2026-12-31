:- use_module(exercise(02/07)).

question("Is a small red bag the same as a small red bag?",
         same_description(bag(red, small, t1), bag(red, small, t1)), yes).
question("Is a bag of unknown color the same as a red one?",
         same_description(bag(_, small, t1), bag(red, small, t1)), no).
question("Could a bag of unknown color be the red one?",
         could_be(bag(_, small, _), bag(red, small, t1)), yes).
question("Could a large bag be the small one?", could_be(bag(_, large, _), bag(red, small, t1)),
         no).
question("After you've asked, is the color still unknown?",
         could_be(bag(Color, small, _), bag(red, small, t1)), first(Color, _)).
question("Could it be the red one, and could it also be the blue one?",
         ( Description = bag(_, small, _), could_be(Description, bag(red, small, t1)),
           could_be(Description, bag(blue, small, t2)) ),
         yes).
question("Is a bag of unknown color ruled out?", ruled_out(bag(_, small, _), bag(red, small, t1)),
         no).
question("Is a large bag ruled out?", ruled_out(bag(_, large, _), bag(red, small, t1)), yes).
question("It isn't this bag. Can it turn out to be a blue one?",
         ( other_bag(bag(Color, small, t1), bag(red, small, t1)), Color = blue ), yes).
question("It isn't this bag. Can it still turn into it later?",
         ( other_bag(bag(Color, small, t1), bag(red, small, t1)), Color = red ), no).
