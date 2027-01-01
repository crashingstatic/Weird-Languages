module Main (main) where

import A08.Ex03DoorStates
import CompileKit
import TestKit

main :: IO ()
main = exercise $ do
  it "a new door has no history" $ history (newDoor 1234) `shouldBe` []
  it "a door remembers what happened, in order" $
    history (lock (close (open (newDoor 1234)))) `shouldBe` ["opened", "closed", "locked"]
  it "the right code unlocks it" $
    fmap (history . open) (unlock 1234 (lock (newDoor 1234))) `shouldBe` Just ["locked", "unlocked", "opened"]
  it "the wrong code doesn't" $ fmap (history . open) (unlock 1111 (lock (newDoor 1234))) `shouldBe` Nothing
  it "GHC accepts opening, closing and locking a new door" $ compiles (snippet "lock (close (open (newDoor 1)))")
  it "GHC rejects closing a door that's closed" $ isRejected "GHC-83865" (snippet "close (newDoor 1)")
  it "GHC rejects closing a door twice" $ isRejected "GHC-83865" (snippet "close (close (open (newDoor 1)))")
  it "GHC rejects opening a door that's open" $ isRejected "GHC-83865" (snippet "open (open (newDoor 1))")
  it "GHC rejects locking a door that's open" $ isRejected "GHC-83865" (snippet "lock (open (newDoor 1))")
  it "GHC rejects opening a door that's locked" $ isRejected "GHC-83865" (snippet "open (lock (newDoor 1))")
  it "GHC rejects unlocking a door that isn't locked" $ isRejected "GHC-83865" (snippet "unlock 1 (newDoor 1)")
  it "GHC rejects closing a door that was just unlocked" $
    isRejected "GHC-83865" (snippet "fmap close (unlock 1 (lock (newDoor 1)))")
  where
    snippet code = ["import A08.Ex03DoorStates", "x = " ++ code]
