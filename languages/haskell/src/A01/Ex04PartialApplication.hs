module A01.Ex04PartialApplication where

import Data.Char (isAlphaNum, toLower)

-- From here on, each function is one big blank. Replace the `_`, and add names for the
-- arguments on the left of `=` when you want them.

-- | Is a number in the range from `low` to `high`, including both ends?
between :: Int -> Int -> Int -> Bool
between = _

-- | Apply a function, then apply it again to the result.
applyTwice :: (a -> a) -> a -> a
applyTwice = _

-- | Apply a function sixteen times.
sixteenTimes :: (a -> a) -> a -> a
sixteenTimes = _

-- | How many of these ages are from 18 to 65?
workingAge :: [Int] -> Int
workingAge = _

-- | Turn a title into the last part of a web address.
slug :: String -> String
slug = _
