module Main (main) where

import A06.Ex01ActionsInAList
import Data.IORef
import TestKit

main :: IO ()
main = exercise $ do
  it "chosen picks actions by name" $ logged (\note -> sequence_ (chosen ["save", "quit"] (menu note))) `gives` ["saved", "bye"]
  it "chosen keeps the order of the menu" $ logged (\note -> sequence_ (chosen ["quit", "open"] (menu note))) `gives` ["opened", "bye"]
  it "chosen ignores names that aren't on the menu" $ logged (\note -> sequence_ (chosen ["print"] (menu note))) `gives` []
  it "picking an action doesn't do it" $ logged (\note -> length (chosen ["open", "save"] (menu note)) `shouldBe` 2) `gives` []
  it "inOrder does everything, from first to last" $ logged (\note -> inOrder (map note ["a", "b", "c"])) `gives` ["a", "b", "c"]
  it "inOrder can do the same action twice" $ logged (\note -> let say = note "hi" in inOrder [say, say]) `gives` ["hi", "hi"]
  it "inOrder with nothing to do" $ logged (\_ -> inOrder []) `gives` []
  it "making a sequence doesn't run it" $ logged (\note -> inOrder [note "a"] `seq` pure ()) `gives` []
  it "times" $ logged (\note -> times 3 (note "knock")) `gives` ["knock", "knock", "knock"]
  it "zero times" $ logged (\note -> times 0 (note "knock")) `gives` []
  where
    menu note = [("open", note "opened"), ("save", note "saved"), ("quit", note "bye")]

    -- Run something that can write notes, and collect them.
    logged :: ((String -> IO ()) -> IO ()) -> IO [String]
    logged use = do
      notes <- newIORef []
      use (\text -> modifyIORef notes (++ [text]))
      readIORef notes
    gives :: IO [String] -> [String] -> Expectation
    action `gives` expected = do
      notes <- action
      notes `shouldBe` expected
