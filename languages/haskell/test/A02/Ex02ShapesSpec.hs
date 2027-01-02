module Main (main) where

import A02.Ex02Shapes
import TestKit

main :: IO ()
main = exercise $ do
  it "area of the simple shapes" $
    map area [Circle 1, Rectangle 3 4, Triangle 3 4 5] `shouldBe` [pi, 12, 6]
  it "area of a group" $ area (Group [Rectangle 3 4, Triangle 3 4 5]) `shouldBe` 18
  it "area of a group in a group" $ area nested `shouldBe` 19
  it "area of an empty group" $ area (Group []) `shouldBe` 0
  it "scaling a group scales what's in it" $
    scale 2 (Group [Rectangle 3 4, Circle 1]) `shouldBe` Group [Rectangle 6 8, Circle 2]
  it "scaling a group in a group" $
    scale 2 nested `shouldBe` Group [Rectangle 6 8, Group [Triangle 6 8 10, Rectangle 2 2]]
  where
    nested = Group [Rectangle 3 4, Group [Triangle 3 4 5, Rectangle 1 1]]
