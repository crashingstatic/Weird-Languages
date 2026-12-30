module Main (main) where

import A01.Ex05MyMapFilter
import Data.Char (isUpper, toUpper)
import TestKit

main :: IO ()
main = exercise $ do
  it "myMap on an empty list" $ myMap (+ 1) [] `shouldBe` ([] :: [Int])
  it "myMap keeps the order" $ myMap (* 10) [1, 2, 3] `shouldBe` [10, 20, 30 :: Int]
  it "myMap can change the type" $ myMap even [1, 2, 3 :: Int] `shouldBe` [False, True, False]
  it "myMap on text" $ myMap toUpper "quiet" `shouldBe` "QUIET"
  it "myFilter on an empty list" $ myFilter even [] `shouldBe` ([] :: [Int])
  it "myFilter keeps the order" $ myFilter even [1 .. 8] `shouldBe` [2, 4, 6, 8 :: Int]
  it "myFilter keeps going after an item that fails" $ myFilter isUpper "aBcDe" `shouldBe` "BD"
  it "myFilter when nothing passes" $ myFilter (> 9) [1, 2, 3] `shouldBe` ([] :: [Int])
  it "myFilter keeps repeated items" $ myFilter odd [3, 3, 4, 3] `shouldBe` [3, 3, 3 :: Int]
