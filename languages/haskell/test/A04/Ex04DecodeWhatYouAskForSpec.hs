module Main (main) where

import A04.Ex03InstancesFromInstances (encode)
import A04.Ex04DecodeWhatYouAskFor
import Data.Word (Word16, Word8)
import TestKit

main :: IO ()
main = exercise $ do
  it "a Word16 takes two bytes" $ decode [1, 2, 99] `shouldBe` Just (258 :: Word16, [99])
  it "a Word16 from the largest two bytes" $ decode [255, 255] `shouldBe` Just (65535 :: Word16, [])
  it "a Word16 with a byte missing" $ decode [1] `shouldBe` (Nothing :: Maybe (Word16, [Word8]))
  it "a Bool" $ map decode [[1, 7], [0]] `shouldBe` [Just (True, [7]), Just (False, [])]
  it "a Bool is only 0 or 1" $ decode [2] `shouldBe` (Nothing :: Maybe (Bool, [Word8]))
  it "a pair" $ decode [1, 0, 80, 5] `shouldBe` Just ((True, 80 :: Word16), [5])
  it "a pair whose second part is missing" $ decode [1] `shouldBe` (Nothing :: Maybe ((Bool, Bool), [Word8]))
  it "a list, with bytes after it" $ decode [2, 5, 6, 7] `shouldBe` Just ([5, 6 :: Word8], [7])
  it "a list that claims more items than there are" $
    decode [200, 5, 6] `shouldBe` (Nothing :: Maybe ([Word8], [Word8]))
  it "the same bytes, read as four different types" $
    ( decodeAll [2, 0, 1, 1] :: Maybe (Word16, (Bool, Bool)),
      decodeAll [2, 0, 1, 1] :: Maybe (Word16, Word16),
      decodeAll [2, 0, 1, 1] :: Maybe [Word8],
      decodeAll [2, 0, 1, 1] :: Maybe (Word8, (Bool, (Bool, Bool)))
    )
      `shouldBe` (Just (512, (True, True)), Just (512, 257), Nothing, Just (2, (False, (True, True))))
  it "decodeAll wants every byte used" $ decodeAll [1, 0] `shouldBe` (Nothing :: Maybe Bool)
  it "decodeAll undoes encode" $ decodeAll (encode message) `shouldBe` Just message
  where
    message = [((80, True), [1, 2]), ((443, False), [])] :: [((Word16, Bool), [Word8])]
