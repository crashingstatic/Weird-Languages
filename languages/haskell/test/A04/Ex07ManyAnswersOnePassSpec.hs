module Main (main) where

import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex02CombineTwo (Spread (..))
import A04.Ex05FoldTheTree ()
import A04.Ex07ManyAnswersOnePass
import TestKit

main :: IO ()
main = exercise $ do
  it "statsOf a list" $ statsOf [4, 9, 2] `shouldBe` Stats {count = 3, total = 15, spread = Spread 2 9}
  it "statsOf nothing" $ statsOf [] `shouldBe` Stats {count = 0, total = 0, spread = NoNumbers}
  it "statsOf a tree" $
    statsOf (Fork (Leaf 4) (Fork (Leaf 9) Dead)) `shouldBe` Stats {count = 2, total = 13, spread = Spread 4 9}
  it "mempty changes nothing, on either side" $
    (mempty <> statsOf [1, 2], statsOf [1, 2] <> mempty) `shouldBe` (statsOf [1, 2], statsOf [1, 2])
  it "two halves can be done separately and combined" $
    statsOf [1 .. 50] <> statsOf [51 .. 100] `shouldBe` statsOf [1 .. 100]
  it "average" $ average (statsOf [1, 2, 6]) `shouldBe` Just 3
  it "average of uneven parts" $ average (statsOf [1] <> statsOf [4, 4, 4]) `shouldBe` Just 3.25
  it "average of nothing" $ average mempty `shouldBe` Nothing
