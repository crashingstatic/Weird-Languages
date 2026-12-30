module Main (main) where

import A03.Ex09TreeOfChoices (Tree (..), bfs, cutoff, dfs)
import A06.Ex07SearchAnyOrder
import Control.Applicative (empty, (<|>))
import Data.List (nub)
import LawKit
import Test.QuickCheck
import TestKit

main :: IO ()
main = exercise $ do
  it "pure is a single answer" $ pure 'x' `shouldBe` Leaf 'x'
  it "an answer is replaced by what follows it" $ (Leaf 3 >>= \n -> Fork (Leaf n) (Leaf (n + 1))) `shouldBe` Fork (Leaf 3) (Leaf 4 :: Tree Int)
  it "forks and dead ends stay where they are" $
    (Fork Dead (Fork (Leaf 1) (Leaf 2)) >>= \n -> if n == 1 then Dead else Leaf 'k') `shouldBe` Fork Dead (Fork Dead (Leaf 'k'))
  it "empty has no answer, and <|> is a choice" $ [empty, Leaf 1 <|> Leaf 2] `shouldBe` [Dead, Fork (Leaf 1) (Leaf 2) :: Tree Int]
  it "a tree has the same answers as the list version, in the same order" $
    holds (forAll (trees 4) (\tree -> forAll (vectorOf 3 (trees 2)) (\nexts -> dfs (tree >>= pick nexts) === (dfs tree >>= dfs . pick nexts))))
  it "from counts up without an end" $ take 5 (dfs (from 7)) `shouldBe` [7, 8, 9, 10, 11]
  it "bfs gets past an endless branch" $
    take 1 (bfs (do n <- from 1; m <- from 1; if n == 4 && m == 5 then pure (n, m) else empty)) `shouldBe` [(4, 5)]
  it "bfs finds triples, with no upper limit" $ length found `shouldBe` 25
  it "each of them is right" $ [t | t@(a, b, c) <- found, a > b || b > c || a * a + b * b /= c * c] `shouldBe` []
  it "none is found twice" $ length (nub found) `shouldBe` 25
  it "none of the small ones is missed" $
    [t | t <- [(3, 4, 5), (6, 8, 10), (5, 12, 13), (9, 12, 15), (8, 15, 17), (12, 16, 20)], t `notElem` found] `shouldBe` []
  it "the tree can be cut off, like any other" $ filter (\(_, _, c) -> c > 60) (dfs (cutoff 15 triples)) `shouldBe` []
  where
    found = take 25 (bfs triples)
    pick nexts n = nexts !! (n `mod` 3)
    trees :: Int -> Gen (Tree Int)
    trees 0 = oneof [Leaf <$> choose (0, 9), elements [Dead]]
    trees depth = oneof [trees 0, Fork <$> trees (depth - 1) <*> trees (depth - 1)]
