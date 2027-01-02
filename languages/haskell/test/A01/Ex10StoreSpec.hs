{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A01.Ex10Store
import TestKit

-- Stores are compared by reading them, never with `==`. The order of the entries is up
-- to the student.

start :: Store Int
start = writeVar "x" 1 (writeVar "y" 2 (writeVar "z" 3 []))

main :: IO ()
main = exercise $ do
  it "an empty store holds nothing" $ readVar "x" ([] :: Store Int) `shouldBe` Nothing
  it "you can read what you wrote" $ map (`readVar` start) ["x", "y", "z"] `shouldBe` [Just 1, Just 2, Just 3]
  it "a name that was never written has no value" $ readVar "w" start `shouldBe` Nothing
  it "writing again replaces the value" $ readVar "y" (writeVar "y" 20 start) `shouldBe` Just 20
  it "writing one name leaves the others alone" $
    map (`readVar` writeVar "y" 20 start) ["x", "z"] `shouldBe` [Just 1, Just 3]
  it "the store you started from doesn't change" $
    let changed = writeVar "x" 99 start
     in (readVar "x" changed, readVar "x" start) `shouldBe` (Just 99, Just 1)
  it "1,000 writes to one name leave one entry" $
    length (foldr (writeVar "n") start [1 .. 1000]) `shouldBe` 4
  it "it can hold text" $ readVar "name" (writeVar "name" "Ada" []) `shouldBe` Just "Ada"
  it "it can hold functions" $
    fmap ($ 20) (readVar "double" (writeVar "double" (* 2) [])) `shouldBe` Just (40 :: Int)
