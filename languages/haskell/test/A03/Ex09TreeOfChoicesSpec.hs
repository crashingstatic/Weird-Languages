{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A03.Ex09TreeOfChoices
import TestKit

main :: IO ()
main = exercise $ do
  it "dfs goes left before right" $ dfs small `shouldBe` "abcd"
  it "bfs gives the nearest answers first" $ bfs small `shouldBe` "dcab"
  it "a dead end has no answers" $ (dfs dead, bfs dead) `shouldBe` ("", "")
  it "dfs is lazy" $ take 3 (dfs rightward) `shouldBe` "xxx"
  it "bfs finds answers beside an endless branch" $ take 3 (bfs leftward) `shouldBe` "xxx"
  it "bfs looks at 16,384 answers" $ length (bfs (cutoff 15 (unfoldTree count 0))) `shouldBe` 16_384
  it "cutoff 0 keeps an answer but no choices" $
    (cutoff 0 (Leaf 'a'), cutoff 0 small) `shouldBe` (Leaf 'a', Dead)
  it "cutoff 2 keeps two levels of choices" $
    cutoff 2 small `shouldBe` Fork (Fork Dead (Leaf 'c')) (Leaf 'd')
  it "cutoff makes an endless tree finite" $ dfs (cutoff 4 leftward) `shouldBe` "xxxx"
  it "unfoldTree builds a whole tree" $
    unfoldTree halve 3 `shouldBe` Fork (Leaf 1) (Fork (Leaf 1) (Leaf 1))
  it "unfoldTree marks dead ends" $ unfoldTree halve 0 `shouldBe` Dead
  it "unfoldTree can build an endless tree" $
    take 1 (bfs (unfoldTree walk (0, ""))) `shouldBe` ["-++++"]
  where
    small = Fork (Fork (Fork (Leaf 'a') (Leaf 'b')) (Leaf 'c')) (Leaf 'd')
    dead = Fork Dead (Fork Dead Dead) :: Tree Char
    rightward = Fork (Leaf 'x') rightward
    leftward = Fork leftward (Leaf 'x')
    -- 14 choices, then an answer
    count :: Int -> Step Int Int
    count n = if n == 14 then Answer n else Split (n + 1) (n + 1)
    halve :: Int -> Step Int Int
    halve 0 = NoAnswer
    halve 1 = Answer 1
    halve n = Split (n `div` 2) (n - n `div` 2)
    -- From 0, subtract 1 or add 4 until you reach 15. The shortest way takes 5 steps.
    walk :: (Int, String) -> Step (Int, String) String
    walk (n, steps)
      | n == 15 = Answer steps
      | otherwise = Split (n - 1, steps ++ "-") (n + 4, steps ++ "+")
