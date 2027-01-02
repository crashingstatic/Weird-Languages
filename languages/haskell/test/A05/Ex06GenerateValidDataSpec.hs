module Main (main) where

import A02.Ex07SearchTree (SearchTree (..), insert, toSortedList)
import A05.Ex06GenerateValidData
import LawKit
import TestKit

main :: IO ()
main = exercise $ do
  it "valid accepts search trees" $ map valid [Empty, leaf 1, Node (leaf 1) 2 (leaf 3)] `shouldBe` [True, True, True]
  it "valid rejects trees that are out of order" $
    map valid [Node (leaf 3) 2 Empty, Node Empty 2 (leaf 1), Node (leaf 2) 2 Empty] `shouldBe` [False, False, False]
  it "valid looks further than one level" $
    map valid [Node (Node Empty 1 (leaf 9)) 5 Empty, Node Empty 5 (Node (leaf 1) 9 Empty)] `shouldBe` [False, False]
  it "every random tree is valid" $ take 1 (filter (not . inOrder . toSortedList) trees) `shouldBe` []
  it "at least half of them hold 5 values or more" $ atLeast 50 ((>= 5) . length . toSortedList)
  it "some are empty" $ atLeast 1 (== Empty)
  it "they aren't lists in disguise: many branch both ways" $ atLeast 50 branches
  it "there are many different values" $ (length (toSortedList (foldr insert Empty (concatMap toSortedList trees))) > 40) `shouldBe` True
  it "insertLaw accepts your insert" $ holds (insertLaw insert)
  it "insertLaw catches one that does nothing" $ catchesABug (insertLaw (\_ tree -> tree))
  it "insertLaw catches one that starts a new tree" $ catchesABug (insertLaw (\new _ -> leaf new))
  it "insertLaw catches one that puts the value at the top" $ catchesABug (insertLaw (\new tree -> Node tree new Empty))
  it "insertLaw catches one that adds another value too" $ catchesABug (insertLaw (\new tree -> insert (new + 1) (insert new tree)))
  it "insertLaw catches one that only goes wrong three levels down" $ catchesABug (insertLaw (deepBug 3))
  where
    leaf n = Node Empty n Empty
    trees = samples 300 searchTrees
    inOrder ns = and (zipWith (<) ns (drop 1 ns))
    atLeast percent test
      | found >= percent = pure ()
      | otherwise = expectationFailure ("only " ++ show found ++ "% are, and it should be " ++ show percent ++ "% or more")
      where
        found = length (filter test trees) * 100 `div` length trees
    branches (Node l@(Node {}) _ r@(Node {})) = l /= r
    branches (Node l _ r) = branches l || branches r
    branches Empty = False
    deepBug :: Int -> Int -> SearchTree Int -> SearchTree Int
    deepBug _ new Empty = leaf new
    deepBug 0 new (Node l x r) = if new < x then Node l x (deepBug 0 new r) else insert new (Node l x r)
    deepBug depth new tree@(Node l x r)
      | new < x = Node (deepBug (depth - 1) new l) x r
      | new > x = Node l x (deepBug (depth - 1) new r)
      | otherwise = tree
