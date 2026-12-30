module Main (main) where

import A02.Ex03NewConstructor
import TestKit

main :: IO ()
main = exercise $ do
  it "describe still works for a download" $
    describe (Download "ana" 512) `shouldBe` "ana downloaded 512 bytes"
  it "describe a password reset" $ describe (PasswordReset "ana") `shouldBe` "ana reset a password"
  it "actor of a password reset" $ actor (PasswordReset "raj") `shouldBe` "raj"
  it "a password reset moves no data" $ bytesMoved (PasswordReset "raj") `shouldBe` 0
  it "a password reset always needs a review" $ needsReview (PasswordReset "raj") `shouldBe` True
  it "the other events are reviewed as before" $
    map needsReview [Login "li", Logout "li", Download "li" 1_000_000, Download "li" 1_000_001]
      `shouldBe` [False, False, False, True]
