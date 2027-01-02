module A01.Ex07OnePossibleAnswer where

-- None of these functions knows what `a`, `b` or `c` is, so none can invent one or look
-- inside one. All they can do is pass along what they were given. That's why there is
-- only one way to write each.

swapArgs :: (a -> b -> c) -> b -> a -> c
swapArgs f b a = f a b

always :: a -> b -> a
always a _ = a

pipe :: (a -> b) -> (b -> c) -> a -> c
pipe f g a = g (f a)

both :: (a -> b) -> (a -> c) -> a -> (b, c)
both f g a = (f a, g a)

unpack :: (a -> b -> c) -> (a, b) -> c
unpack f (a, b) = f a b

share :: (a -> b -> c) -> (a -> b) -> a -> c
share f g a = f a (g a)
