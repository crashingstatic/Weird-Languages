module A07.Ex02Lift where

import Control.Monad.State (StateT, get, lift, modify, put)

-- In both functions, the state is an Int, and the steps underneath are I/O.

-- get and put belong to StateT, so they're used as they are. Printing belongs to the IO
-- underneath, and `lift` brings it up.

-- | Print each line with a number in front: "1: first", "2: second". The state is the
-- number of the next line. The first argument prints one line.
printNumbered :: (String -> IO ()) -> [String] -> StateT Int IO ()
printNumbered _ [] = pure ()
printNumbered printLine (line : rest) = do
  n <- get
  lift (printLine (show n ++ ": " ++ line))
  put (n + 1)
  printNumbered printLine rest

-- | Ask until an answer is good, and give it. The state counts the questions.
askUntil :: (String -> Maybe a) -> IO String -> StateT Int IO a
askUntil check ask = do
  modify (+ 1)
  answer <- lift ask
  case check answer of
    Just good -> pure good
    Nothing -> askUntil check ask
