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
