module Main (main) where

import A01.Ex03WalkAList
import TestKit

main :: IO ()
main = exercise $ do
  it "an empty list has nothing to count" $ countWhere even [] `shouldBe` 0
  it "counts even numbers" $ countWhere even [1 .. 10] `shouldBe` 5
  it "keeps going after an item that doesn't pass" $ countWhere even [1, 1, 2] `shouldBe` 1
  it "keeps going after an item that passes" $ countWhere even [2, 1, 2, 2] `shouldBe` 3
  it "works on text" $ countWhere (== 's') "mississippi" `shouldBe` 4
  it "handles 100,000 items" $ countWhere (> 0) [1 .. 100_000] `shouldBe` 100_000
