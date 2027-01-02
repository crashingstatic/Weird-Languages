{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A03.Ex09TreeOfChoices (Tree (..), dfs)
import A08.Ex10ParallelSearch
import Control.Monad (replicateM)
import LawKit
import System.IO.Unsafe (unsafePerformIO)
import Test.QuickCheck (Gen, chooseInt, frequency)
import TestKit
import Threads

main :: IO ()
main = exercise $ do
  it "one answer" $ dfsWith 2 (Leaf 'a') >>= (`shouldBe` "a")
  it "no answer" $ dfsWith 2 (Fork Dead Dead) >>= (`shouldBe` "")
  it "answers come from left to right" $
    dfsWith 2 (Fork (Fork (Leaf 'a') (Fork (Leaf 'b') Dead)) (Leaf 'c')) >>= (`shouldBe` "abc")
  it "an answer near the top doesn't jump the line" $
    dfsWith 2 (Fork (Fork (Fork (Leaf 'a') (Leaf 'b')) (Leaf 'c')) (Leaf 'd')) >>= (`shouldBe` "abcd")
  it "one, two and eight workers find the same as dfs, in 60 random trees" $ do
    let trees = samples 60 (tree 7)
    found <- traverse (\workers -> traverse (dfsWith workers) trees) [1, 2, 8]
    found `shouldBe` replicate 3 (map dfs trees)
  it "1024 answers, ten times in a row" $ do
    runs <- replicateM 10 (dfsWith 8 (full 10 0))
    filter (/= [0 .. 1023]) runs `shouldBe` []
  it "a tree that only leans to one side" $
    dfsWith 4 (foldr (Fork . Leaf) Dead [1 .. 200]) >>= (`shouldBe` [1 .. 200 :: Int])
  it "two workers can work out two branches at the same time" $ do
    meeting <- newMeeting
    let branch side = unsafePerformIO (Leaf side <$ meet meeting side)
    dfsWith 2 (Fork (branch True) (branch False)) >>= (`shouldBe` [True, False])
  it "two workers can work out two answers at the same time" $ do
    meeting <- newMeeting
    let answer side = unsafePerformIO (side <$ meet meeting side)
    dfsWith 2 (Fork (Leaf (answer True)) (Leaf (answer False))) >>= (`shouldBe` [True, False])

-- | A random tree with at most this many levels of choices.
tree :: Int -> Gen (Tree Int)
tree depth =
  frequency
    [ (2, Leaf <$> chooseInt (0, 99)),
      (1, pure Dead),
      (if depth > 0 then 6 else 0, Fork <$> tree (depth - 1) <*> tree (depth - 1))
    ]

-- | A tree with an answer at the end of every way.
full :: Int -> Int -> Tree Int
full 0 n = Leaf n
full depth n = Fork (full (depth - 1) (2 * n)) (full (depth - 1) (2 * n + 1))
