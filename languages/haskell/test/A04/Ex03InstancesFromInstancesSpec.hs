module Main (main) where

import A04.Ex03InstancesFromInstances
import CompileKit
import Data.Word (Word16, Word8)
import TestKit

main :: IO ()
main = exercise $ do
  it "a pair of bytes" $ encode (7 :: Word8, 9 :: Word8) `shouldBe` [7, 9]
  it "a pair of different types" $ encode (True, 258 :: Word16) `shouldBe` [1, 1, 2]
  it "a list starts with its length" $ encode [5, 6, 7 :: Word8] `shouldBe` [3, 5, 6, 7]
  it "the length counts items, not bytes" $ encode [1, 2 :: Word16] `shouldBe` [2, 0, 1, 0, 2]
  it "an empty list" $ encode ([] :: [Bool]) `shouldBe` [0]
  it "a pair in a pair" $ encode ((1 :: Word8, True), 2 :: Word8) `shouldBe` [1, 1, 2]
  it "a list of pairs of a port and a flag" $
    encode [(80 :: Word16, False), (443, True)] `shouldBe` [2, 0, 80, 0, 1, 187, 1]
  it "a list of lists" $ encode [[1], [2, 3 :: Word8]] `shouldBe` [2, 1, 1, 2, 2, 3]
  it "GHC accepts a list of pairs" $
    compiles ["import A04.Ex03InstancesFromInstances", "bytes = encode [(True, False)]"]
  it "GHC rejects a list of functions" $
    isRejected "GHC-39999" ["import A04.Ex03InstancesFromInstances", "bytes = encode [not]"]
