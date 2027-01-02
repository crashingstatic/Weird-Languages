module A05.Ex05CheckAnyMonoid where

-- Nothing here says which type we're testing. The type of the values decides which <> and
-- which mempty are used, so this works for every Monoid, including ones nobody has
-- written yet.

-- | The names of the Monoid laws that these three values break: "associative",
-- "left identity" and "right identity", in this order.
brokenLaws :: (Eq a, Monoid a) => a -> a -> a -> [String]
brokenLaws a b c = [name | (name, ok) <- laws, not ok]
  where
    laws =
      [ ("associative", (a <> b) <> c == a <> (b <> c)),
        ("left identity", mempty <> a == a),
        ("right identity", a <> mempty == a)
      ]

-- Each step rounds, so it matters which two numbers are added first. If a million of them
-- are added on eight cores, the total can depend on how the work was split.

-- | Three numbers that show that `Sum Double` breaks a law.
proof :: (Double, Double, Double)
proof = (0.1, 0.2, 0.3)
