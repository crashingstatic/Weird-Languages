module Main (main) where

import A06.Ex06MultipleDwelling
import Data.List (nub, sort)
import TestKit

main :: IO ()
main = exercise $ do
  it "nobody shares a floor" $ [b | b <- arrangements, sort (floorsOf b) /= [1 .. 5]] `shouldBe` []
  it "there are 120 arrangements" $ length arrangements `shouldBe` 120
  it "and they're all different" $ length (nub (map floorsOf arrangements)) `shouldBe` 120
  it "the puzzle has one solution" $ length dwellings `shouldBe` 1
  it "the solution" $ map floorsOf dwellings `shouldBe` [[3, 2, 4, 5, 1]]
  where
    floorsOf (Building b c f m s) = [b, c, f, m, s]
