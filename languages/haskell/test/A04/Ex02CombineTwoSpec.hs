module Main (main) where

import A04.Ex02CombineTwo
import TestKit

main :: IO ()
main = exercise $ do
  it "combining keeps the smallest and the largest" $ Spread 3 8 <> Spread 5 9 `shouldBe` Spread 3 9
  it "one spread can lie inside the other" $ Spread 4 5 <> Spread 1 9 `shouldBe` Spread 1 9
  it "NoNumbers changes nothing, on either side" $
    (NoNumbers <> Spread 1 2, Spread 1 2 <> NoNumbers) `shouldBe` (Spread 1 2, Spread 1 2)
  it "mempty changes nothing, on either side" $
    (mempty <> Spread 1 2, Spread 1 2 <> mempty) `shouldBe` (Spread 1 2, Spread 1 2)
  it "spreadOf a list" $ spreadOf [4, -2, 9, 3] `shouldBe` Spread (-2) 9
  it "spreadOf one number" $ spreadOf [7] `shouldBe` Spread 7 7
  it "spreadOf nothing" $ spreadOf [] `shouldBe` NoNumbers
