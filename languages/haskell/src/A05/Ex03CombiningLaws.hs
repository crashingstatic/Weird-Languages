module A05.Ex03CombiningLaws where

import A04.Ex02CombineTwo (Spread (..), spreadOf)
import Test.QuickCheck

-- | A random spread is the spread of some random numbers.
instance Arbitrary Spread where
  arbitrary = fmap spreadOf arbitrary

-- | It doesn't matter which two you combine first.
associative :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Spread -> Bool
associative op a b c = op (op a b) c == _

-- | Combining with `nothing` changes nothing, on either side.
identity :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Bool
identity op nothing a = _ && _

-- | The order doesn't matter. A Monoid doesn't have to obey this one.
commutative :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Bool
commutative op a b = _

-- | Obeys `associative` and `identity`, and isn't `<>`.
sneaky :: Spread -> Spread -> Spread
sneaky a b = _
