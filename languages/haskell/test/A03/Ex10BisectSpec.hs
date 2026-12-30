{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A03.Ex10Bisect
import TestKit

main :: IO ()
main = exercise $ do
  it "halves of an even count" $ halves (Interval 0 7) `shouldBe` (Interval 0 3, Interval 4 7)
  it "halves of an odd count put the extra number on the left" $
    halves (Interval 1 5) `shouldBe` (Interval 1 3, Interval 4 5)
  it "halves of two numbers" $ halves (Interval 8 9) `shouldBe` (Interval 8 8, Interval 9 9)
  it "halves of an interval near the largest Int" $
    halves (Interval (maxBound - 3) maxBound)
      `shouldBe` (Interval (maxBound - 3) (maxBound - 2), Interval (maxBound - 1) maxBound)
  it "bisect finds the square root of 1,522,756 among 2 billion numbers" $
    bisect (squareIs 1_522_756) (Interval 0 2_000_000_000) `shouldBe` Just 1234
  it "bisect says so when nothing passes" $ bisect (squareIs 1_522_757) (Interval 0 2_000_000_000) `shouldBe` Nothing
  it "bisect gives the smallest number that passes" $
    bisect (atLeast 700) (Interval 0 1_000_000) `shouldBe` Just 700
  it "bisect uses Always for a whole interval" $ bisect (const Always) (Interval 5 maxBound) `shouldBe` Just 5
  it "bisect of an interval with no numbers" $ bisect (const Always) (Interval 5 4) `shouldBe` Nothing
  it "a single number that the test is unsure about doesn't count" $
    bisect (const Unsure) (Interval 0 100) `shouldBe` Nothing
  where
    squareIs n (Interval a b)
      | b * b < n || a * a > n = Never
      | a == b = Always
      | otherwise = Unsure
    atLeast n (Interval a b)
      | a >= n = Always
      | b < n = Never
      | otherwise = Unsure
