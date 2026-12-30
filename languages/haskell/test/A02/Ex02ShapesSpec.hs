module Main (main) where

import A02.Ex02Shapes
import TestKit

main :: IO ()
main = exercise $ do
  it "area of a circle" $ area (Circle 1) `shouldBe` pi
  it "area of a 3 by 4 rectangle" $ area (Rectangle 3 4) `shouldBe` 12
  it "area of a 3-4-5 triangle" $ area (Triangle 3 4 5) `shouldBe` 6
  it "area of a 6-8-10 triangle" $ area (Triangle 6 8 10) `shouldBe` 24
  it "scaling a rectangle changes both sides" $ scale 2 (Rectangle 3 4) `shouldBe` Rectangle 6 8
  it "a shape scaled by 2 has 4 times the area" $
    map (area . scale 2) [Rectangle 3 4, Triangle 3 4 5] `shouldBe` [48, 24]
