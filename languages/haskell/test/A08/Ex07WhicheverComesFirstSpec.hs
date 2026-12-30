module Main (main) where

import A08.Ex06WaitForFunds (deposit, transfer, withdraw)
import A08.Ex07WhicheverComesFirst
import Control.Concurrent.STM (atomically, newTVarIO, orElse, readTVarIO, retry, writeTVar, STM)
import TestKit
import Threads

main :: IO ()
main = exercise $ do
  it "whichever does the first one if it's ready" $ do
    (a, b) <- (,) <$> newTVarIO 10 <*> newTVarIO 10
    done <- atomically (whichever (withdraw a 5) (withdraw b 5))
    balances <- traverse readTVarIO [a, b]
    (done, balances) `shouldBe` (Left (), [5, 10])
  it "or else the second" $ do
    (a, b) <- (,) <$> newTVarIO 0 <*> newTVarIO 10
    done <- atomically (whichever (withdraw a 5) ('b' <$ withdraw b 5))
    balances <- traverse readTVarIO [a, b]
    (done, balances) `shouldBe` (Right 'b', [0, 5])
  it "if neither is ready, it waits for both" $ do
    (a, b) <- (,) <$> newTVarIO 0 <*> newTVarIO 0
    payment <- start (atomically (whichever (withdraw a 5) (withdraw b 5)))
    early <- isWaiting payment
    atomically (deposit b 5)
    done <- result payment
    (early, done) `shouldBe` (True, Right ())
  it "a first one that got halfway is undone" $ do
    (a, b) <- (,) <$> newTVarIO 0 <*> newTVarIO 0
    done <- atomically (whichever (deposit a 100 >> transfer b a 5) (pure 'x'))
    balances <- traverse readTVarIO [a, b]
    (done, balances) `shouldBe` (Right 'x', [0, 0])
  it "payFromAny takes the first account with enough, and only that one" $ do
    accounts <- traverse newTVarIO [1, 20, 300]
    name <- atomically (payFromAny (zip ["a", "b", "c"] accounts) 10)
    balances <- traverse readTVarIO accounts
    (name, balances) `shouldBe` ("b", [1, 10, 300])
  it "payFromAny waits until any of them has enough" $ do
    accounts <- traverse newTVarIO [1, 2, 3]
    payment <- start (atomically (payFromAny (zip ["a", "b", "c"] accounts) 10))
    early <- isWaiting payment
    mapM_ (\account -> atomically (deposit account 9)) (drop 1 accounts)
    name <- result payment
    (early, name) `shouldBe` (True, "b")
  it "without any accounts, payFromAny isn't ready" $
    atomically (payFromAny [] 10 `orElse` pure "nobody") >>= (`shouldBe` "nobody")
  it "unlessStopped does what's ready, even if it was stopped" $ do
    stop <- newTVarIO True
    atomically (unlessStopped stop (pure 'x')) >>= (`shouldBe` Just 'x')
  it "unlessStopped waits, until it's ready" $ do
    (stop, account) <- (,) <$> newTVarIO False <*> newTVarIO 0
    payment <- start (atomically (unlessStopped stop (withdraw account 5)))
    early <- isWaiting payment
    atomically (deposit account 5)
    done <- result payment
    (early, done) `shouldBe` (True, Just ())
  it "or until it's stopped" $ do
    stop <- newTVarIO False
    payment <- start (atomically (unlessStopped stop (retry :: STM Int)))
    early <- isWaiting payment
    atomically (writeTVar stop True)
    done <- result payment
    (early, done) `shouldBe` (True, Nothing)
