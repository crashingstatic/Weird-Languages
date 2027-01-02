The number is an argument of a call that hasn't returned. A change is another call, with another
argument. Nothing was overwritten, and still the counter is at 5 now, and was at 32 before. From the
outside, it looks like an object with a field. Inside, it's the recursion that you've known since your
first module.

Each branch has to end with the next call, and the one for `value` is easily forgotten. Then the counter
answers once, and is gone. The second question goes to nobody, and waits forever.

A loop that never returns would need more and more stack in C. Here, the call is the last thing that the
function does, so nothing is left to come back to, and the process can run for years. In Clojure, you had
to write `recur` for that.

Nobody else can see these arguments, or change them. If you want to know the number, you have to ask. To
think about: what does `value` return if two people press buttons while your question is on its way?
