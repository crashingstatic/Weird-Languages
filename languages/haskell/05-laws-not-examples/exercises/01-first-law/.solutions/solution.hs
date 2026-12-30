module A05.Ex01FirstLaw where

import A01.Ex08RunLength (decode, encode)

-- The encoder and decoder are arguments, so each law can be tried on broken ones too.

-- A law has no example values in it. It says what must be true for every xs, and the
-- computer chooses them.

-- | Decoding gives back what was encoded.
roundTrip :: ([Bool] -> [(Int, Bool)]) -> ([(Int, Bool)] -> [Bool]) -> [Bool] -> Bool
roundTrip enc dec xs = dec (enc xs) == xs

-- The first law accepts an encoder that never groups anything. This one doesn't, but it
-- accepts an encoder that always gives []. You need both.

-- | Runs are as long as possible: two runs next to each other never hold the same item.
runsAreLongest :: ([Bool] -> [(Int, Bool)]) -> [Bool] -> Bool
runsAreLongest enc xs = and (zipWith (\(_, a) (_, b) -> a /= b) runs (drop 1 runs))
  where
    runs = enc xs

-- | The same laws, about your own code from exercise 01/08.
myRoundTrip, myRunsAreLongest :: [Bool] -> Bool
myRoundTrip = roundTrip encode decode
myRunsAreLongest = runsAreLongest encode
