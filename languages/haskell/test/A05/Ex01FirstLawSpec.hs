module Main (main) where

import A05.Ex01FirstLaw
import Data.List (group)
import LawKit
import TestKit

main :: IO ()
main = exercise $ do
  it "roundTrip accepts a correct pair" $ holds (roundTrip runs expand)
  it "roundTrip catches an encoder that loses the last run" $ catchesABug (roundTrip (dropLast . runs) expand)
  it "roundTrip catches a decoder that ignores the counts" $ catchesABug (roundTrip runs (map snd))
  it "roundTrip catches a decoder that works backwards" $ catchesABug (roundTrip runs (reverse . expand))
  it "roundTrip can't catch an encoder that never groups" $ holds (roundTrip (map single) expand)
  it "runsAreLongest accepts a correct encoder" $ holds (runsAreLongest runs)
  it "runsAreLongest catches an encoder that never groups" $ catchesABug (runsAreLongest (map single))
  it "runsAreLongest catches an encoder that splits 3 into 1 and 2" $ catchesABug (runsAreLongest (concatMap uneven . runs))
  it "runsAreLongest can't catch an encoder that gives nothing" $ holds (runsAreLongest (const []))
  it "your code from 01/08 obeys the first law" $ holds myRoundTrip
  it "your code from 01/08 obeys the second law" $ holds myRunsAreLongest
  where
    runs = map (\xs -> (length xs, and xs)) . group
    expand = concatMap (uncurry replicate)
    dropLast xs = take (length xs - 1) xs
    single x = (1, x)
    uneven (3, x) = [(1, x), (2, x)]
    uneven run = [run]
