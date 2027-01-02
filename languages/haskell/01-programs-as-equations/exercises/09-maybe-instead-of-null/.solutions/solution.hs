module A01.Ex09MaybeInsteadOfNull where

safeHead :: [a] -> Maybe a
safeHead [] = Nothing
safeHead (x : _) = Just x

-- The smallest `Int` has no positive twin, so minBound / -1 doesn't fit. In C that's
-- undefined behavior. `quot` in Clojure gives you the negative number back without a word,
-- and `div` throws.

safeDiv :: Int -> Int -> Maybe Int
safeDiv _ 0 = Nothing
safeDiv n (-1) | n == minBound = Nothing
safeDiv n d = Just (n `div` d)

firstMatch :: (a -> Bool) -> [a] -> Maybe a
firstMatch test = safeHead . filter test

-- Every step can fail, and the types won't let you forget one. The price is this
-- staircase, where each step repeats "Nothing -> Nothing". That repetition is a pattern,
-- and exercise 06/02 gives it a name.

fullBoxes :: [(String, [Int])] -> String -> Int -> Maybe Int
fullBoxes catalog item count =
  case firstMatch (\(name, _) -> name == item) catalog of
    Nothing -> Nothing
    Just (_, sizes) -> case safeHead sizes of
      Nothing -> Nothing
      Just size -> safeDiv count size
