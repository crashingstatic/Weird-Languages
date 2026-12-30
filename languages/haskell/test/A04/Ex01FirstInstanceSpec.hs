module Main (main) where

import A04.Ex01FirstInstance
import Data.List (sort)
import TestKit

main :: IO ()
main = exercise $ do
  it "the major number counts first" $ compare (Version 2 0 0) (Version 1 9 9) `shouldBe` GT
  it "then the minor number, as a number: 9.10 is newer than 9.9" $
    compare (Version 9 9 5) (Version 9 10 0) `shouldBe` LT
  it "then the patch number" $ compare (Version 1 2 3) (Version 1 2 4) `shouldBe` LT
  it "equal versions" $ compare (Version 1 2 3) (Version 1 2 3) `shouldBe` EQ
  it "you get max for free" $ max (Version 1 2 0) (Version 1 1 9) `shouldBe` Version 1 2 0
  it "you get sort and maximum for free" $
    (sort versions, maximum versions)
      `shouldBe` ([Version 0 9 9, Version 1 0 0, Version 1 0 2, Version 1 1 0], Version 1 1 0)
  it "tooOld leaves out the version you need" $
    tooOld (Version 1 0 2) versions `shouldBe` [Version 1 0 0, Version 0 9 9]
  where
    versions = [Version 1 0 2, Version 1 1 0, Version 1 0 0, Version 0 9 9]
