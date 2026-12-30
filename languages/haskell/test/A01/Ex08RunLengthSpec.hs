{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A01.Ex08RunLength
import Control.Monad (replicateM)
import TestKit

main :: IO ()
main = exercise $ do
  it "encode an empty list" $ encode "" `shouldBe` []
  it "encode a single item" $ encode "z" `shouldBe` [(1, 'z')]
  it "encode text" $ encode "aaabcc" `shouldBe` [(3, 'a'), (1, 'b'), (2, 'c')]
  it "encode keeps separate runs of the same item apart" $
    encode "aba" `shouldBe` [(1, 'a'), (1, 'b'), (1, 'a')]
  it "encode works on numbers" $ encode [7, 7, 0 :: Int] `shouldBe` [(2, 7), (1, 0)]
  it "decode an empty list" $ decode [] `shouldBe` ""
  it "decode text" $ decode [(3, 'a'), (1, 'b'), (2, 'c')] `shouldBe` "aaabcc"
  it "decode undoes encode for every text of up to 6 letters made of a and b" $
    filter (\text -> decode (encode text) /= text) texts `shouldBe` []
  it "encode never leaves two runs of the same item side by side" $
    filter (\text -> let items = map snd (encode text) in or (zipWith (==) items (drop 1 items))) texts
      `shouldBe` []
  where
    texts = concatMap (`replicateM` "ab") [0 .. 6]
