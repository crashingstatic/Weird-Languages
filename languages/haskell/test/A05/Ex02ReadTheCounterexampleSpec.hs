module Main (main) where

import A05.Ex02ReadTheCounterexample
import LawKit
import Test.QuickCheck
import TestKit

main :: IO ()
main = exercise $ do
  it "the law holds for every safe list of fields" $ holds (forAllShrink fieldLists shrink splitUndoesJoin)
  it "nothing unsafe is called safe" $ [fs | fs <- small, safe fs, not (survives fs)] `shouldBe` []
  it "nothing safe is called unsafe" $ [fs | fs <- small, not (safe fs), survives fs] `shouldBe` []
  where
    survives fs = fromLine (toLine fs) == fs
    fieldLists = resize 8 (listOf (listOf (elements "abcdefgh,")))
    small = [[]] ++ [[f] | f <- strings] ++ [[f, g] | f <- strings, g <- strings]
    strings = ["", "a", ",", "ab", "a,", ",a", ",,", ";", " ", "\n"]
