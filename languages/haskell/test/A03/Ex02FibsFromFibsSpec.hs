module Main (main) where

import A03.Ex02FibsFromFibs
import TestKit

main :: IO ()
main = exercise $ do
  it "fibs starts with 0, 1, 1, 2, 3, 5, 8" $ take 7 fibs `shouldBe` [0, 1, 1, 2, 3, 5, 8]
  it "the 90th" $ fibs !! 90 `shouldBe` 2880067194370816120
  it "the 1,000th has 209 digits" $ length (show (fibs !! 1000)) `shouldBe` 209
  it "runningTotals of [3, 1, 4]" $ runningTotals [3, 1, 4] `shouldBe` [3, 4, 8]
  it "runningTotals of nothing" $ runningTotals [] `shouldBe` []
  it "runningTotals of an endless list" $ take 5 (runningTotals [1 ..]) `shouldBe` [1, 3, 6, 10, 15]
