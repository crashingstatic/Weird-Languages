module Main (main) where

import A01.Ex03WalkAList
import TestKit

main :: IO ()
main = exercise $ do
  it "countWhere counts even numbers" $ countWhere even [1 .. 10] `shouldBe` 5
  it "countWhere works on text" $ countWhere (== 's') "mississippi" `shouldBe` 4
  it "climbs up and down" $ climbs [3, 1, 4, 5] `shouldBe` 2
  it "climbs all the way" $ climbs [1, 2, 3] `shouldBe` 2
  it "an equal neighbor isn't a climb" $ climbs [2, 2, 2] `shouldBe` 0
  it "nothing to compare with" $ map climbs [[], [7]] `shouldBe` [0, 0]
  it "handles 100,000 items" $ climbs [1 .. 100_000] `shouldBe` 99_999
