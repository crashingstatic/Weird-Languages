module A06.Ex02AndThen where

import A01.Ex09MaybeInsteadOfNull (firstMatch, safeDiv, safeHead)

-- | Go on with the value, if there is one.
andThenMaybe :: Maybe a -> (a -> Maybe b) -> Maybe b
andThenMaybe Nothing _ = Nothing
andThenMaybe (Just a) next = _

-- | Go on with the value, unless something went wrong.
andThenEither :: Either e a -> (a -> Either e b) -> Either e b
andThenEither (Left problem) _ = _
andThenEither (Right a) next = _

-- | Go on with every item, and join the results.
andThenList :: [a] -> (a -> [b]) -> [b]
andThenList items next = _

-- | How many full boxes a number of items will fill. This is 01/09 again, without the
-- staircase.
fullBoxes :: [(String, [Int])] -> String -> Int -> Maybe Int
fullBoxes catalog item count =
  firstMatch (\(name, _) -> name == item) catalog `andThenMaybe` \(_, sizes) ->
    safeHead sizes `andThenMaybe` \size ->
      _
