module A07.Ex01StackTwoEffects where

import Control.Monad.State (StateT, evalStateT, get, lift, put)
import Data.Foldable (traverse_)
import Text.Read (readMaybe)

-- | A step that has a stack of numbers, and that can stop with a message.
type Calculator = StateT [Int] (Either String)

-- | Stop. The next exercise explains `lift`.
stop :: String -> Calculator a
stop message = lift (Left message)

push :: Int -> Calculator ()
push n = do
  stack <- get
  put (n : stack)

-- | Take the top number off the stack.
pop :: Calculator Int
pop = do
  stack <- get
  case stack of
    [] -> stop "the stack is empty"
    top : rest -> do
      put rest
      pure top

-- Only `pop` checks for an empty stack. Everything built from it stops by itself, and
-- nothing here passes the stack along or looks for a Left.

-- | Do one word of the input: an operator, or a number.
step :: String -> Calculator ()
step "+" = binary (\a b -> pure (a + b))
step "-" = binary (\a b -> pure (a - b))
step "*" = binary (\a b -> pure (a * b))
step "/" = binary (\a b -> if b == 0 then stop "division by zero" else pure (a `div` b))
step word = case readMaybe word of
  Just n -> push n
  Nothing -> stop ("I don't know " ++ word)

-- | Take two numbers, and push the result. The second one is on top.
binary :: (Int -> Int -> Calculator Int) -> Calculator ()
binary operation = do
  b <- pop
  a <- pop
  result <- operation a b
  push result

-- | "2 3 + 4 *" is (2 + 3) * 4.
calculate :: String -> Either String Int
calculate text = evalStateT (traverse_ step (words text) >> pop) []
