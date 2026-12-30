module A05.Ex05CheckAnyMonoid where

-- | The names of the Monoid laws that these three values break: "associative",
-- "left identity" and "right identity", in this order.
brokenLaws :: (Eq a, Monoid a) => a -> a -> a -> [String]
brokenLaws a b c = _
