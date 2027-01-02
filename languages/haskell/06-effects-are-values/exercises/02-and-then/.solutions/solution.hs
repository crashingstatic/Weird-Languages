module A06.Ex02AndThen where

import A01.Ex09MaybeInsteadOfNull (firstMatch, safeDiv, safeHead)

-- Three types, and one idea: here's a result of some kind, and here's what to do next with
-- the value inside. Each type has its own way to go on.

-- | Go on with the value, if there is one.
andThenMaybe :: Maybe a -> (a -> Maybe b) -> Maybe b
andThenMaybe Nothing _ = Nothing
andThenMaybe (Just a) next = next a

-- | Go on with the value, unless something went wrong.
andThenEither :: Either e a -> (a -> Either e b) -> Either e b
andThenEither (Left problem) _ = Left problem
andThenEither (Right a) next = next a

-- | Go on with every item, and join the results.
andThenList :: [a] -> (a -> [b]) -> [b]
andThenList items next = concatMap next items

-- `Nothing -> Nothing` was in every step of the staircase. Now it's in one place.

-- | How many full boxes a number of items will fill. This is 01/09 again, without the
-- staircase.
fullBoxes :: [(String, [Int])] -> String -> Int -> Maybe Int
fullBoxes catalog item count =
  firstMatch (\(name, _) -> name == item) catalog `andThenMaybe` \(_, sizes) ->
    safeHead sizes `andThenMaybe` \size ->
      safeDiv count size
