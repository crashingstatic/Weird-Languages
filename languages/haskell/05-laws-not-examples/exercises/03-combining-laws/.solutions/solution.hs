module A05.Ex03CombiningLaws where

import A04.Ex02CombineTwo (Spread (..), spreadOf)
import Test.QuickCheck

-- | A random spread is the spread of some random numbers.
instance Arbitrary Spread where
  arbitrary = fmap spreadOf arbitrary

-- | It doesn't matter which two you combine first.
associative :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Spread -> Bool
associative op a b c = op (op a b) c == op a (op b c)

-- | Combining with `nothing` changes nothing, on either side.
identity :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Bool
identity op nothing a = op nothing a == a && op a nothing == a

-- Lists are a Monoid, and [1] ++ [2] isn't [2] ++ [1].

-- | The order doesn't matter. A Monoid doesn't have to obey this one.
commutative :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Bool
commutative op a b = op a b == op b a

-- This keeps the first one that has numbers. It's a good Monoid, just not the one you wanted.
-- Laws find many bugs, but they can't know what you meant.

-- | Obeys `associative` and `identity`, and isn't `<>`.
sneaky :: Spread -> Spread -> Spread
sneaky NoNumbers b = b
sneaky a _ = a
