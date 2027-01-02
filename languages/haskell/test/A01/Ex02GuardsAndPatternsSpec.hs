module Main (main) where

import A01.Ex02GuardsAndPatterns
import TestKit

main :: IO ()
main = exercise $ do
  it "clamp leaves a number inside the range alone" $
    map (clamp 0 10) [0, 5, 10] `shouldBe` [0, 5, 10]
  it "clamp raises a number below the range" $ clamp 0 10 (-3) `shouldBe` 0
  it "clamp lowers a number above the range" $ clamp 0 10 11 `shouldBe` 10
  it "clamp works for a range that doesn't start at 0" $
    map (clamp 5 7) [4 .. 8] `shouldBe` [5, 5, 6, 7, 7]
  it "fizzBuzz from 1 to 15" $
    map fizzBuzz [1 .. 15]
      `shouldBe` ["1", "2", "Fizz", "4", "Buzz", "Fizz", "7", "8", "Fizz", "Buzz", "11", "Fizz", "13", "14", "FizzBuzz"]
