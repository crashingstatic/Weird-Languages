module Main (main) where

import A01.Ex06MyFoldr
import TestKit

main :: IO ()
main = exercise $ do
  it "myFoldr adds up a list" $ myFoldr (+) 0 [1 .. 10] `shouldBe` (55 :: Int)
  it "myFoldr on an empty list gives the end value" $ myFoldr (+) 7 [] `shouldBe` (7 :: Int)
  it "myFoldr with (:) and [] rebuilds the list" $ myFoldr (:) [] "same" `shouldBe` "same"
  it "myFoldr groups from the right: 10 - (3 - (2 - 0))" $
    myFoldr (-) 0 [10, 3, 2] `shouldBe` (9 :: Int)
  it "myFoldr can build a different type" $
    myFoldr (\n text -> show n ++ "," ++ text) "end" [1, 2, 3 :: Int] `shouldBe` "1,2,3,end"
  it "countByFold" $ map (countByFold even) [[], [1, 1, 2], [2, 1, 2, 2 :: Int]] `shouldBe` [0, 1, 3]
  it "mapByFold keeps the order" $ mapByFold show [1, 2, 3 :: Int] `shouldBe` ["1", "2", "3"]
  it "filterByFold keeps the order" $ filterByFold odd [1 .. 7] `shouldBe` [1, 3, 5, 7 :: Int]
