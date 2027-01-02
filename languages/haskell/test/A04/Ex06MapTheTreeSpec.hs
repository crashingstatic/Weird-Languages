module Main (main) where

import A02.Ex07SearchTree (fromList, member, toSortedList)
import A03.Ex09TreeOfChoices (Tree (..), bfs)
import A04.Ex06MapTheTree
import TestKit

main :: IO ()
main = exercise $ do
  it "fmap changes every answer and keeps the shape" $
    fmap (* 10) tree `shouldBe` Fork (Leaf 10) (Fork Dead (Leaf 20))
  it "fmap can change the type" $ fmap even tree `shouldBe` Fork (Leaf False) (Fork Dead (Leaf True))
  it "fmap works on an endless tree" $ take 3 (bfs (fmap (+ 1) (endless 0))) `shouldBe` [1, 2, 3]
  it "showAll for a list, a Maybe and a Tree" $
    (showAll [1, 2 :: Int], showAll (Just True), showAll tree)
      `shouldBe` (["1", "2"], Just "True", Fork (Leaf "1") (Fork Dead (Leaf "2")))
  it "mapSearchTree changes every value" $ toSortedList (mapSearchTree (* 2) numbers) `shouldBe` [2, 4 .. 20]
  it "mapSearchTree keeps the tree in order when the function reverses it" $
    toSortedList (mapSearchTree negate numbers) `shouldBe` [-10 .. -1]
  it "every value can still be found" $
    filter (not . (`member` mapSearchTree negate numbers)) [-10 .. -1] `shouldBe` []
  it "values that become equal appear once" $ toSortedList (mapSearchTree (`div` 5) numbers) `shouldBe` [0, 1, 2]
  where
    tree = Fork (Leaf 1) (Fork Dead (Leaf 2)) :: Tree Int
    endless n = Fork (Leaf n) (endless (n + 1)) :: Tree Int
    numbers = fromList [5, 2, 8, 1, 9, 3, 10, 4, 7, 6 :: Int]
