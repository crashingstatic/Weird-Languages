{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A01.Ex09MaybeInsteadOfNull
import TestKit

catalog :: [(String, [Int])]
catalog =
  [ ("mug", [6, 12]),
    ("lamp", [1]),
    ("poster", []),
    ("rug", [0, 4]),
    ("mug", [100])
  ]

main :: IO ()
main = exercise $ do
  it "safeHead" $ safeHead [3, 4, 5 :: Int] `shouldBe` Just 3
  it "safeHead of an empty list" $ safeHead "" `shouldBe` Nothing
  it "safeDiv" $ safeDiv 17 5 `shouldBe` Just 3
  it "safeDiv rounds down, even below zero" $ safeDiv (-7) 2 `shouldBe` Just (-4)
  it "safeDiv by zero" $ map (`safeDiv` 0) [-1, 0, 1] `shouldBe` [Nothing, Nothing, Nothing]
  it "safeDiv by -1" $ safeDiv 5 (-1) `shouldBe` Just (-5)
  it "safeDiv when the answer doesn't fit in an Int" $ safeDiv minBound (-1) `shouldBe` Nothing
  it "safeDiv of the smallest Int by something else" $ safeDiv minBound 1 `shouldBe` Just minBound
  it "firstMatch finds the first one" $ firstMatch (> 3) [1, 5, 2, 9 :: Int] `shouldBe` Just 5
  it "firstMatch when nothing matches" $ firstMatch (> 3) [1, 2 :: Int] `shouldBe` Nothing
  it "fullBoxes uses the first listed size" $ fullBoxes catalog "mug" 20 `shouldBe` Just 3
  it "fullBoxes can be zero" $ fullBoxes catalog "mug" 5 `shouldBe` Just 0
  it "fullBoxes for an unknown product" $ fullBoxes catalog "sofa" 20 `shouldBe` Nothing
  it "fullBoxes when no size is listed" $ fullBoxes catalog "poster" 20 `shouldBe` Nothing
  it "fullBoxes when the first size is zero" $ fullBoxes catalog "rug" 20 `shouldBe` Nothing
