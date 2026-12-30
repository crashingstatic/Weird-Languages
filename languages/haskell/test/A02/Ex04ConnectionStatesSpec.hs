module Main (main) where

import A02.Ex04ConnectionStates
import CompileKit
import TestKit

main :: IO ()
main = exercise $ do
  it "starts on the first try" $ start `shouldBe` Connecting 1
  it "opens when the server accepts" $ accepted "s-42" start `shouldBe` Open "s-42"
  it "a late answer doesn't reopen a closed connection" $ accepted "s-42" Closed `shouldBe` Closed
  it "a second answer doesn't replace the session" $ accepted "s-43" (Open "s-42") `shouldBe` Open "s-42"
  it "tries again after a timeout" $
    map timedOut [Connecting 1, Connecting 2] `shouldBe` [Connecting 2, Connecting 3]
  it "fails after the third try" $
    timedOut (timedOut (timedOut start)) `shouldBe` Failed "no answer after 3 tries"
  it "a timeout means nothing to an open connection" $ timedOut (Open "s-42") `shouldBe` Open "s-42"
  it "closes from any state" $
    map close [Connecting 2, Open "s-42", Failed "no route", Closed] `shouldBe` [Closed, Closed, Closed, Closed]
  it "only an open connection has a session" $
    map session [Connecting 2, Open "s-42", Failed "no route", Closed]
      `shouldBe` [Nothing, Just "s-42", Nothing, Nothing]
  it "GHC accepts an open connection with a session" $
    compiles ["import A02.Ex04ConnectionStates", "connection :: Connection", "connection = Open \"s-42\""]
  it "GHC rejects a closed connection with a session" $
    isRejected "GHC-83865" ["import A02.Ex04ConnectionStates", "connection :: Connection", "connection = Closed \"s-42\""]
  it "GHC rejects a failed connection without a reason" $
    isRejected "GHC-83865" ["import A02.Ex04ConnectionStates", "connection :: Connection", "connection = Failed"]
