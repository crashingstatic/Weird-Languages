:- use_module(exercise(03/07)).

add_all([], Queue, Queue).
add_all([X|Xs], Queue0, Queue) :- add_last(X, Queue0, Queue1), add_all(Xs, Queue1, Queue).

fill(N, Queue) :- numlist(1, N, Xs), empty_queue(Empty), add_all(Xs, Empty, Queue).

fill_and_count(N, Count) :- fill(N, Queue), contents(Queue, List), length(List, Count).

% within_100(Goal): Goal has an answer within 100 steps of work.
within_100(Goal) :-
    call_with_inference_limit(Goal, 100, Status), Status \== inference_limit_exceeded.

question("What's in a queue after adding 1, 2 and 3?", ( fill(3, Q), contents(Q, List) ),
         first(List, [1, 2, 3])).
question("What comes out first?", ( fill(3, Q), take_first(X, Q, _) ), set(X, [1])).
question("What's left after taking two?",
         ( fill(3, Q), take_first(_, Q, Q1), take_first(_, Q1, Q2), contents(Q2, List) ),
         first(List, [3])).
question("Can you add after taking one out?",
         ( fill(2, Q), take_first(_, Q, Q1), add_last(new, Q1, Q2), contents(Q2, List) ),
         first(List, [2, new])).
question("Can you take something from an empty queue?", ( empty_queue(Q), take_first(_, Q, _) ),
         no).
question("Can you take something after taking the last one?",
         ( fill(1, Q), take_first(_, Q, Q1), take_first(_, Q1, _) ), no).
question("Can you add 2,000 items quickly?", fill_and_count(2000, Count),
         work(50000, first(Count, 2000))).
question("What do you get from one queue followed by another?",
         ( fill(2, Q1), fill(3, Q2), followed_by(Q1, Q2, Q), contents(Q, List) ),
         first(List, [1, 2, 1, 2, 3])).
question("Can you add to the two queues together?",
         ( fill(1, Q1), fill(1, Q2), followed_by(Q1, Q2, Q3), add_last(new, Q3, Q),
           contents(Q, List) ),
         first(List, [1, 1, new])).
question("Can you join two queues of 1,000 items without walking through them?",
         ( fill(1000, Q1), fill(1000, Q2), within_100(followed_by(Q1, Q2, Q)), contents(Q, List),
           length(List, N) ),
         first(N, 2000)).
