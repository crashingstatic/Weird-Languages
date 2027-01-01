module Main (main) where

import A01.Ex04PartialApplication
import TestKit

main :: IO ()
main = exercise $ do
  it "between includes both ends" $
    map (between 3 5) [2 .. 6] `shouldBe` [False, True, True, True, False]
  it "applyTwice on a number" $ applyTwice (+ 3) 10 `shouldBe` 16
  it "applyTwice on text" $ applyTwice ('!' :) "hi" `shouldBe` "!!hi"
  it "applyTwice works with a partly applied function" $
    applyTwice (map (* 2)) [1, 2, 3] `shouldBe` [4, 8, 12]
  it "sixteenTimes" $ sixteenTimes (+ 1) 0 `shouldBe` 16
  it "workingAge counts 18 and 65, but not 17 or 66" $
    workingAge [17, 18, 40, 65, 66] `shouldBe` 3
  it "workingAge of nobody" $ workingAge [] `shouldBe` 0
  it "slug of one word" $ slug "Haskell" `shouldBe` "haskell"
  it "slug turns spaces into dashes" $ slug "Programs As Equations" `shouldBe` "programs-as-equations"
  it "slug drops punctuation but keeps digits" $ slug "What's new in 9.10?" `shouldBe` "whats-new-in-910"
  it "slug drops a dash that was already there" $ slug "Type-Driven Design" `shouldBe` "typedriven-design"
