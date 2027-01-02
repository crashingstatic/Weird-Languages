module A01.Ex07OnePossibleAnswer where

-- The types are the whole specification. There are no comments to help you, because you
-- won't need any.

swapArgs :: (a -> b -> c) -> b -> a -> c
swapArgs = _

always :: a -> b -> a
always = _

pipe :: (a -> b) -> (b -> c) -> a -> c
pipe = _

both :: (a -> b) -> (a -> c) -> a -> (b, c)
both = _

unpack :: (a -> b -> c) -> (a, b) -> c
unpack = _

share :: (a -> b -> c) -> (a -> b) -> a -> c
share = _
