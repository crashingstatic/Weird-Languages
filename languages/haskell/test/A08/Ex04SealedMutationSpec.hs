module Main (main) where

import A08.Ex04SealedMutation
import Data.Array.Unboxed (bounds, (!))
import TestKit

main :: IO ()
main = exercise $ do
  it "the sieve has an answer for each number up to the limit" $ bounds (sieve 30) `shouldBe` (0, 30)
  it "it knows which are prime" $ map (sieve 30 !) [0, 1, 2, 3, 4, 9, 25, 29] `shouldBe` [False, False, True, True, False, False, False, True]
  it "the smallest sieve" $ map (sieve 1 !) [0, 1] `shouldBe` [False, False]
  it "the primes up to 50" $ primesUpTo 50 `shouldBe` [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47]
  it "the limit counts" $ map (last . primesUpTo) [2, 3, 4, 49, 97] `shouldBe` [2, 3, 3, 47, 97]
  it "there are none below 2" $ map primesUpTo [1, 0, -5] `shouldBe` [[], [], []]
  it "it agrees with the definition up to 500" $
    primesUpTo 500 `shouldBe` [n | n <- [2 .. 500], null [d | d <- [2 .. n - 1], n `mod` d == 0]]
  it "it's fast enough for 200,000" $ length (primesUpTo 200000) `shouldBe` 17984
  it "asking twice gives the same answer" $ (primesUpTo 100 == primesUpTo 100, length (primesUpTo 100)) `shouldBe` (True, 25)
