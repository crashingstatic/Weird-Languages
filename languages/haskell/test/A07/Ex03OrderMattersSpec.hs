module Main (main) where

import A07.Ex03OrderMatters
import Control.Monad.Except (throwError)
import Control.Monad.State (put)
import TestKit

main :: IO ()
main = exercise $ do
  it "without a failure, both give the result and the last state" $
    (undoing (put 'b' >> pure 7) 'a', keeping (put 'b' >> pure 7) 'a') `shouldBe` ((Right 7, 'b'), (Right 7 :: Either String Int, 'b'))
  it "undoing gives the state from before" $ undoing (put 'b' >> throwError "no") 'a' `shouldBe` (Left "no" :: Either String (), 'a')
  it "keeping gives the state at the failure" $ keeping (put 'b' >> throwError "no") 'a' `shouldBe` (Left "no" :: Either String (), 'b')
  it "a caught failure is undone too" $ snd (undoing (put 'b' >> try (put 'c' >> throwError "no" >> pure ())) 'a') `shouldBe` 'b'
  it "or kept" $ snd (keeping (put 'b' >> try (put 'c' >> throwError "no" >> pure ())) 'a') `shouldBe` 'c'
  it "the right password, on the third attempt" $
    logins ["a", "b", "swordfish"] `shouldBe` [Left "wrong password", Left "wrong password", Right ()]
  it "after three attempts, even the right one is too late" $
    logins ["a", "b", "c", "swordfish"] `shouldBe` [Left "wrong password", Left "wrong password", Left "wrong password", Left "locked"]
  it "transfers move money" $ transfers [30, 20] (100, 0) `shouldBe` (50, 50)
  it "a transfer that fails moves nothing" $ transfers [30, 500, 20] (100, 0) `shouldBe` (50, 50)
