module Main (main) where

import A02.Ex07SearchTree
import TestKit

main :: IO ()
main = exercise $ do
  it "insert into an empty tree" $ insert 'm' Empty `shouldBe` Node Empty 'm' Empty
  it "smaller values go left and larger ones go right" $
    insert 'z' (insert 'a' (insert 'm' Empty))
      `shouldBe` Node (Node Empty 'a' Empty) 'm' (Node Empty 'z' Empty)
  it "inserting a value twice changes nothing" $
    let tree = insert 3 (insert 5 (insert 4 Empty)) in insert 3 tree `shouldBe` (tree :: SearchTree Int)
  it "toSortedList gives the values in order" $
    toSortedList (fromList [5, 2, 8, 1, 9, 3]) `shouldBe` [1, 2, 3, 5, 8, 9 :: Int]
  it "toSortedList leaves out duplicates" $ toSortedList (fromList "mississippi") `shouldBe` "imps"
  it "toSortedList of an empty tree" $ toSortedList (Empty :: SearchTree Int) `shouldBe` []
  it "member finds every value that was inserted" $
    filter (not . (`member` numbers)) scattered `shouldBe` []
  it "member doesn't find anything else" $
    filter (`member` numbers) ([-3 .. 0] ++ [101 .. 110]) `shouldBe` []
  it "it works for any type that has an order" $
    toSortedList (fromList [("b", 1), ("a", 2), ("a", 1)]) `shouldBe` [("a", 1), ("a", 2), ("b", 1 :: Int)]
  it "delete takes out one value, and the rest stay in order" $
    [n | n <- [1 .. 100], toSortedList (delete n numbers) /= filter (/= n) [1 .. 100]] `shouldBe` []
  it "deleting a value that isn't there changes nothing" $ delete 0 numbers `shouldBe` numbers
  it "you can delete until nothing is left" $ foldr delete numbers [1 .. 100] `shouldBe` Empty
  where
    scattered = [(n * 37) `mod` 101 | n <- [1 .. 100]] :: [Int]
    numbers = fromList scattered
