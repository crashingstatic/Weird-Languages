module Main (main) where

import A03.Ex04Hamming
import TestKit

main :: IO ()
main = exercise $ do
  it "merge keeps the order" $ merge [1, 4, 9] [2, 3, 10] `shouldBe` [1, 2, 3, 4, 9, 10]
  it "merge keeps one copy of a number that's in both" $ merge [2, 4, 6] [3, 6, 9] `shouldBe` [2, 3, 4, 6, 9]
  it "merge with an empty list" $ (merge [] [1, 2], merge [1, 2] []) `shouldBe` ([1, 2], [1, 2])
  it "merge works on endless lists" $
    take 6 (merge (iterate (+ 2) 0) (iterate (+ 3) 0)) `shouldBe` [0, 2, 3, 4, 6, 8]
  it "the first 15" $ take 15 hamming `shouldBe` [1, 2, 3, 4, 5, 6, 8, 9, 10, 12, 15, 16, 18, 20, 24]
  it "the 1,691st is the last one below 2 to the power of 31" $
    (hamming !! 1690, hamming !! 1691) `shouldBe` (2125764000, 2147483648)
