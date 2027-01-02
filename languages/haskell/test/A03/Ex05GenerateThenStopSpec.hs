module Main (main) where

import A03.Ex05GenerateThenStop
import TestKit

main :: IO ()
main = exercise $ do
  it "within stops at the second of two close items" $ within 0.5 [1, 5, 8, 8.4, 8.5] `shouldBe` 8.4
  it "within compares neighbors, not the first item" $ within 1 [10, 7, 4, 1, 0.5] `shouldBe` 0.5
  it "within doesn't mind which of the two is larger" $ within 0.5 [9, 5, 4.75, 1] `shouldBe` 4.75
  it "within doesn't look further than it has to" $ within 0 [1, 2, 2, undefined] `shouldBe` 2
  it "within gives the last item if the list ends" $ within 0.1 [1, 2, 3] `shouldBe` 3
  it "guesses for 2 start with 1, 1.5" $ take 2 (guesses 2) `shouldBe` [1, 1.5]
  it "squareRoot of 2, 144 and a million" $
    map (rounded . squareRoot 1e-9) [2, 144, 1e6] `shouldBe` [1.4142, 12, 1000]
  it "slopes of x * x at 3 start with 7, 6.5, 6.25" $
    take 3 (slopes (\x -> x * x) 3) `shouldBe` [7, 6.5, 6.25]
  it "slopeAt for x * x at 3" $ rounded (slopeAt 1e-6 (\x -> x * x) 3) `shouldBe` 6
  it "slopeAt for sin at 0" $ rounded (slopeAt 1e-6 sin 0) `shouldBe` 1
  where
    rounded x = fromIntegral (round (x * 10_000) :: Int) / 10_000 :: Double
