module A08.Ex04SealedMutation where

import Control.Monad (forM_, when)
import Data.Array.ST (newArray, readArray, runSTUArray, writeArray)
import Data.Array.Unboxed (UArray, assocs)

-- | For each number from 0 to the limit: is it a prime? The limit is at least 1.
sieve :: Int -> UArray Int Bool
sieve limit = _

-- | The primes up to and including a limit, in order.
primesUpTo :: Int -> [Int]
primesUpTo limit = _
