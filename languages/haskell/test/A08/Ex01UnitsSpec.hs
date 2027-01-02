module Main (main) where

import A08.Ex01Units
import CompileKit
import TestKit

main :: IO ()
main = exercise $ do
  it "feet to meters" $ toMeters (feet 1000) `shouldBe` meters 304.8
  it "meters to feet" $ toFeet (meters 304.8) `shouldBe` feet 1000
  it "a sum of both, once they have the same unit" $
    add (meters 5) (toMeters (feet 1000)) `shouldBe` meters 309.8
  it "GHC accepts feet plus feet" $ compiles (snippet "add (feet 1) (feet 2)")
  it "GHC rejects meters plus feet" $ isRejected "GHC-83865" (snippet "add (meters 1) (feet 2)")
  it "GHC rejects converting twice" $ isRejected "GHC-83865" (snippet "toMeters (toMeters (feet 1))")
  it "GHC rejects converting twice the other way" $ isRejected "GHC-83865" (snippet "toFeet (toFeet (meters 1))")
  it "GHC accepts converting there and back" $ compiles (snippet "toMeters (toFeet (meters 1))")
  it "GHC knows that feet plus feet is feet" $
    isRejected "GHC-83865" (snippet "toFeet (add (feet 1) (feet 2))")
  where
    snippet code = ["import A08.Ex01Units", "x = " ++ code]
