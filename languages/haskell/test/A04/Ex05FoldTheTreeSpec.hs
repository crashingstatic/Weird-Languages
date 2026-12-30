module Main (main) where

import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex02CombineTwo (Spread (..))
import A04.Ex05FoldTheTree
import Data.Foldable (toList)
import TestKit

main :: IO ()
main = exercise $ do
  it "foldMap combines from left to right" $ foldMap show tree `shouldBe` "3172"
  it "foldMap of a dead end" $ foldMap show (Dead :: Tree Int) `shouldBe` ""
  it "you get toList and length for free" $ (toList tree, length tree) `shouldBe` ([3, 17, 2], 3)
  it "you get sum, product and maximum for free" $ (sum tree, product tree, maximum tree) `shouldBe` (22, 102, 17)
  it "you get elem for free" $ (17 `elem` tree, 18 `elem` tree) `shouldBe` (True, False)
  it "searching stops at the first match, even in an endless tree" $ 5 `elem` endless 0 `shouldBe` True
  it "spreadOfTree" $ spreadOfTree tree `shouldBe` Spread 2 17
  it "spreadOfTree of a dead end" $ spreadOfTree Dead `shouldBe` NoNumbers
  it "anyAnswer" $ (anyAnswer even tree, anyAnswer (> 20) tree) `shouldBe` (True, False)
  it "anyAnswer stops at the first match" $ anyAnswer (> 100) (endless 0) `shouldBe` True
  where
    tree = Fork (Fork (Leaf 3) Dead) (Fork (Leaf 17) (Leaf 2)) :: Tree Int
    endless n = Fork (Leaf n) (endless (n + 1)) :: Tree Int
