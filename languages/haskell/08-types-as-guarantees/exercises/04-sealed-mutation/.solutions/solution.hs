module A08.Ex04SealedMutation where

import Control.Monad (forM_, when)
import Data.Array.ST (newArray, readArray, runSTUArray, writeArray)
import Data.Array.Unboxed (UArray, assocs)

-- Inside, this is the loop you'd write in C, and it changes one block of memory in place.
-- Outside, it's a function from a number to an array, as pure as any other.

-- | For each number from 0 to the limit: is it a prime? The limit is at least 1.
sieve :: Int -> UArray Int Bool
sieve limit = runSTUArray $ do
  table <- newArray (0, limit) True
  writeArray table 0 False
  writeArray table 1 False
  forM_ (takeWhile (\n -> n * n <= limit) [2 ..]) $ \n -> do
    prime <- readArray table n
    when prime $
      forM_ [n * n, n * n + n .. limit] $ \multiple ->
        writeArray table multiple False
  pure table

-- | The primes up to and including a limit, in order.
primesUpTo :: Int -> [Int]
primesUpTo limit
  | limit < 2 = []
  | otherwise = [n | (n, True) <- assocs (sieve limit)]
