{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A08.Ex09WorkerPool
import Control.Concurrent (threadDelay)
import Control.Concurrent.STM (atomically, modifyTVar', newTVarIO, readTVar, readTVarIO, writeTVar)
import Control.Monad (replicateM)
import Data.List (sort)
import TestKit
import Threads

main :: IO ()
main = exercise $ do
  it "one worker does every job" $ do
    results <- pool 1 (\n -> pure ([], [n * 2])) [1, 2, 3 :: Int]
    sort results `shouldBe` [2, 4, 6 :: Int]
  it "four workers do every job once" $ do
    results <- pool 4 (\n -> pure ([], [n])) [1 .. 100 :: Int]
    sort results `shouldBe` [1 .. 100 :: Int]
  it "a job can have several results, or none" $ do
    results <- pool 2 (\n -> pure ([], replicate n n)) [0, 1, 2, 3 :: Int]
    sort results `shouldBe` [1, 2, 2, 3, 3, 3 :: Int]
  it "jobs that come out of other jobs are done too" $ do
    results <- pool 3 halve [(0, 63)]
    sort results `shouldBe` [0 .. 63]
  it "without any jobs, it stops right away" $ do
    results <- pool 3 halve []
    results `shouldBe` []
  it "it stops with more workers than jobs" $ do
    results <- pool 8 halve [(5, 5)]
    results `shouldBe` [5]
  it "two workers work at the same time" $ do
    meeting <- newMeeting
    results <- pool 2 (\side -> ([], [side]) <$ meet meeting side) [True, False]
    sort results `shouldBe` [False, True]
  it "a worker with nothing to do waits for the others" $ do
    meeting <- newMeeting
    -- The first job takes a while. Then there are two jobs that need a worker each.
    let work Nothing = ([Just True, Just False], []) <$ threadDelay 50_000
        work (Just side) = ([], [side]) <$ meet meeting side
    results <- pool 2 work [Nothing]
    sort results `shouldBe` [False, True]
  it "there are never more jobs in progress than workers" $ do
    (now, most) <- (,) <$> newTVarIO (0 :: Int) <*> newTVarIO 0
    let work () = do
          atomically $ do
            modifyTVar' now (+ 1)
            count <- readTVar now
            modifyTVar' most (max count)
          threadDelay 2_000
          atomically (modifyTVar' now (subtract 1))
          pure ([], [()])
    _ <- pool 3 work (replicate 30 ())
    readTVarIO most >>= (`shouldBe` 3)
  it "it's finished when it says so" $ do
    finished <- newTVarIO False
    _ <- pool 2 (\slow -> if slow then (([], [()]) <$ threadDelay 50_000) <* atomically (writeTVar finished True) else pure ([], [])) [True, False]
    readTVarIO finished >>= (`shouldBe` True)
  it "100 runs in a row all find everything" $ do
    runs <- replicateM 100 (pool 4 halve [(0, 31)])
    filter ((/= [0 .. 31]) . sort) runs `shouldBe` []

-- | A range is split in two, until there's one number left.
halve :: (Int, Int) -> IO ([(Int, Int)], [Int])
halve (low, high)
  | low == high = pure ([], [low])
  | otherwise = pure ([(low, middle), (middle + 1, high)], [])
  where
    middle = (low + high) `div` 2
