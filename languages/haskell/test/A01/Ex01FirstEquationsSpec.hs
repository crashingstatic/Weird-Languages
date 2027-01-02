module Main (main) where

import A01.Ex01FirstEquations
import TestKit

main :: IO ()
main = exercise $ do
  it "area of a 3 by 4 rectangle" $ area 3 4 `shouldBe` 12
  it "area of a flat rectangle" $ area 9 0 `shouldBe` 0
  it "perimeter of a 3 by 4 rectangle" $ perimeter 3 4 `shouldBe` 14
  it "perimeter of a 1 by 10 rectangle" $ perimeter 1 10 `shouldBe` 22
