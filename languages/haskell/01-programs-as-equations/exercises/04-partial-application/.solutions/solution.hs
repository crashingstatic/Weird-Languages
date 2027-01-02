module A01.Ex04PartialApplication where

import Data.Char (isAlphaNum, toLower)

-- | Is a number in the range from `low` to `high`, including both ends?
between :: Int -> Int -> Int -> Bool
between low high n = low <= n && n <= high

-- | Apply a function, then apply it again to the result.
applyTwice :: (a -> a) -> a -> a
applyTwice f = f . f

-- `applyTwice` takes one argument and gives a function, so it can be given to itself.
-- Doing something n times, twice, is n * n times. That happens two times here: 2, 4, 16.

-- | Apply a function sixteen times.
sixteenTimes :: (a -> a) -> a -> a
sixteenTimes = applyTwice applyTwice applyTwice

-- `between` takes the number last so that `between 18 65` is useful by itself. Put the
-- argument that changes most often at the end.

-- | How many of these ages are from 18 to 65?
workingAge :: [Int] -> Int
workingAge = length . filter (between 18 65)

-- No argument is named here. The pipeline describes a new function made of old ones.

-- | Turn a title into the last part of a web address.
slug :: String -> String
slug = map dash . filter keep . map toLower
  where
    keep c = isAlphaNum c || c == ' '
    dash c = if c == ' ' then '-' else c
