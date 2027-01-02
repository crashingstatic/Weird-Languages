module Main (main) where

import A07.Ex02Lift
import Control.Monad.State (runStateT)
import Data.IORef
import TestKit
import Text.Read (readMaybe)

main :: IO ()
main = exercise $ do
  it "printNumbered numbers the lines, in order" $ do
    (_, printed) <- collecting (\out -> runStateT (printNumbered out ["first", "second", "third"]) 1)
    printed `shouldBe` ["1: first", "2: second", "3: third"]
  it "printNumbered can start anywhere, and leaves the next number" $ do
    ((_, next), printed) <- collecting (\out -> runStateT (printNumbered out ["a", "b"]) 10)
    (printed, next) `shouldBe` (["10: a", "11: b"], 12)
  it "two calls in a row go on counting" $ do
    (_, printed) <- collecting (\out -> runStateT (printNumbered out ["a"] >> printNumbered out ["b"]) 1)
    printed `shouldBe` ["1: a", "2: b"]
  it "askUntil gives the first good answer" $ do
    ask <- answering ["", "abc", "42", "43"]
    result <- runStateT (askUntil number ask) 0
    result `shouldBe` (42, 3)
  it "askUntil asks once if the first answer is good" $ do
    ask <- answering ["7", "8"]
    result <- runStateT (askUntil number ask) 0
    result `shouldBe` (7, 1)
  it "askUntil goes on from the count it's given" $ do
    ask <- answering ["7"]
    result <- runStateT (askUntil number ask) 5
    result `shouldBe` (7, 6)
  where
    number = readMaybe :: String -> Maybe Int
    collecting use = do
      lines' <- newIORef []
      result <- use (\line -> modifyIORef lines' (++ [line]))
      printed <- readIORef lines'
      pure (result, printed :: [String])
    answering answers = do
      left <- newIORef answers
      pure (atomicModifyIORef left (\as -> (drop 1 as, concat (take 1 as))))
