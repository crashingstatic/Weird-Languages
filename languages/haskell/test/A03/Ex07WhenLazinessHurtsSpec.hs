module Main (main) where

import A03.Ex07WhenLazinessHurts
import TestKit

main :: IO ()
main = exercise $ do
  it "average of a short list" $ average [1, 2, 6] `shouldBe` 3
  it "average of 3 million numbers" $ average [1 .. 3_000_000] `shouldBe` 1_500_000.5
  it "tally of a short list" $ tally even [1, 2, 3, 4, 6] `shouldBe` (3, 2)
  it "tally of 3 million items that pass" $ tally (> 0) [1 .. 3_000_000 :: Int] `shouldBe` (3_000_000, 0)
  it "tally of 3 million items that don't" $ tally (< 0) [1 .. 3_000_000 :: Int] `shouldBe` (0, 3_000_000)
