module Main (main) where

import A03.Ex01EndlessLists
import TestKit

main :: IO ()
main = exercise $ do
  it "countFrom 5 starts with 5, 6, 7" $ take 3 (countFrom 5) `shouldBe` [5, 6, 7]
  it "countFrom reaches 10,000" $ countFrom 0 !! 10_000 `shouldBe` 10_000
  it "powersOfTwo starts with 1, 2, 4, 8" $ take 4 powersOfTwo `shouldBe` [1, 2, 4, 8]
  it "powersOfTwo has 2 to the power of 100" $ powersOfTwo !! 100 `shouldBe` 2 ^ (100 :: Int)
  it "squaresBelow 50" $ squaresBelow 50 `shouldBe` [0, 1, 4, 9, 16, 25, 36, 49]
  it "squaresBelow leaves out the limit" $ squaresBelow 49 `shouldBe` [0, 1, 4, 9, 16, 25, 36]
