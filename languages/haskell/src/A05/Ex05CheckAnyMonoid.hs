module A05.Ex05CheckAnyMonoid where

-- | The names of the Monoid laws that these three values break: "associative",
-- "left identity" and "right identity", in this order.
brokenLaws :: (Eq a, Monoid a) => a -> a -> a -> [String]
brokenLaws a b c = _

-- | Three numbers that show that `Sum Double` breaks a law.
proof :: (Double, Double, Double)
proof = _
