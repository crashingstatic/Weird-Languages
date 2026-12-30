module Main (main) where

import A01.Ex07OnePossibleAnswer
import TestKit

main :: IO ()
main = exercise $ do
  it "swapArgs" $ swapArgs (-) 1 10 `shouldBe` (9 :: Int)
  it "always" $ always 'x' "ignored" `shouldBe` 'x'
  it "pipe" $ pipe length even "four" `shouldBe` True
  it "both" $ both length reverse "abc" `shouldBe` (3, "cba")
  it "unpack" $ unpack (++) ("left", "right") `shouldBe` "leftright"
  it "share" $ share (,) (* 2) 21 `shouldBe` (21, 42 :: Int)
