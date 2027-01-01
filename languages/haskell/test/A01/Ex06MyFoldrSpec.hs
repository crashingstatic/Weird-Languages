module Main (main) where

import A01.Ex06MyFoldr
import TestKit

main :: IO ()
main = exercise $ do
  it "myFoldr adds up a list" $ myFoldr (+) 0 [1 .. 10] `shouldBe` (55 :: Int)
  it "myFoldr on an empty list gives the end value" $ myFoldr (+) 7 [] `shouldBe` (7 :: Int)
  it "myFoldr with (:) and [] rebuilds the list" $ myFoldr (:) [] "same" `shouldBe` "same"
  it "myFoldr isn't reduce" $ myFoldr (-) 0 [10, 3, 2] `shouldBe` (9 :: Int)
  it "myFoldr can build a different type" $
    myFoldr (\n text -> show n ++ "," ++ text) "end" [1, 2, 3 :: Int] `shouldBe` "1,2,3,end"
  it "mapByFold keeps the order" $ mapByFold show [1, 2, 3 :: Int] `shouldBe` ["1", "2", "3"]
  it "filterByFold keeps the order" $ filterByFold odd [1 .. 7] `shouldBe` [1, 3, 5, 7 :: Int]
  it "takeWhileByFold stops at the first item that fails" $
    takeWhileByFold even [2, 4, 5, 6] `shouldBe` [2, 4 :: Int]
  it "takeWhileByFold when the first item fails" $ takeWhileByFold even [1, 2] `shouldBe` ([] :: [Int])
  it "takeWhileByFold when nothing fails" $ takeWhileByFold even [2, 4] `shouldBe` [2, 4 :: Int]
