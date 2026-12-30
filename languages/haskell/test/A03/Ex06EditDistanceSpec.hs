module Main (main) where

import A03.Ex06EditDistance
import TestKit

main :: IO ()
main = exercise $ do
  it "the same text needs no edits" $ distance "same" "same" `shouldBe` 0
  it "one replaced character" $ distance "cat" "cut" `shouldBe` 1
  it "one added character, at either end" $ (distance "at" "cat", distance "ca" "cat") `shouldBe` (1, 1)
  it "from nothing, and to nothing" $ (distance "" "abc", distance "abc" "") `shouldBe` (3, 3)
  it "kitten to sitting" $ distance "kitten" "sitting" `shouldBe` 3
  it "sunday to saturday" $ distance "sunday" "saturday" `shouldBe` 3
  it "it's the same in both directions" $
    distance "intention" "execution" `shouldBe` distance "execution" "intention"
  it "two texts of 200 characters" $
    distance (take 200 (cycle "abcde")) (take 200 (cycle "abxde")) `shouldBe` 40
