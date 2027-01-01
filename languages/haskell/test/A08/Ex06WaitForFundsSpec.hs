module Main (main) where

import A08.Ex06WaitForFunds
import Control.Concurrent.STM (atomically, newTVarIO, readTVarIO)
import Control.Monad (forM, replicateM, replicateM_)
import TestKit
import Threads

main :: IO ()
main = exercise $ do
  it "deposit adds money" $ do
    account <- newTVarIO 10
    atomically (deposit account 5)
    readTVarIO account >>= (`shouldBe` 15)
  it "withdraw takes money, down to the last cent" $ do
    account <- newTVarIO 10
    atomically (withdraw account 10)
    readTVarIO account >>= (`shouldBe` 0)
  it "withdraw waits until there's enough" $ do
    account <- newTVarIO 10
    withdrawal <- start (atomically (withdraw account 50))
    early <- isWaiting withdrawal
    atomically (deposit account 30)
    stillEarly <- isWaiting withdrawal
    atomically (deposit account 30)
    result withdrawal
    left <- readTVarIO account
    (early, stillEarly, left) `shouldBe` (True, True, 20)
  it "transfer moves money" $ do
    (a, b) <- (,) <$> newTVarIO 10 <*> newTVarIO 1
    atomically (transfer a b 4)
    balances <- traverse readTVarIO [a, b]
    balances `shouldBe` [6, 5]
  it "while a transfer waits, nothing has moved" $ do
    (a, b) <- (,) <$> newTVarIO 10 <*> newTVarIO 0
    payment <- start (atomically (transfer a b 50))
    early <- isWaiting payment
    before <- traverse readTVarIO [a, b]
    atomically (deposit a 40)
    result payment
    after <- traverse readTVarIO [a, b]
    (early, before, after) `shouldBe` (True, [10, 0], [0, 50])
  it "one transfer can wake up another" $ do
    (a, b, c) <- (,,) <$> newTVarIO 50 <*> newTVarIO 0 <*> newTVarIO 0
    payment <- start (atomically (transfer b c 50))
    early <- isWaiting payment
    atomically (transfer a b 50)
    result payment
    balances <- traverse readTVarIO [a, b, c]
    (early, balances) `shouldBe` (True, [0, 0, 50])
  it "an account that pays itself has the same balance as before" $ do
    account <- newTVarIO 10
    atomically (transfer account account 4)
    readTVarIO account >>= (`shouldBe` 10)
  it "payAll pays everybody at once" $ do
    (a, b, c) <- (,,) <$> newTVarIO 10 <*> newTVarIO 0 <*> newTVarIO 0
    atomically (payAll a [(b, 6), (c, 3)])
    balances <- traverse readTVarIO [a, b, c]
    balances `shouldBe` [1, 6, 3]
  it "payAll pays nobody until there's enough for everybody" $ do
    (a, b, c) <- (,,) <$> newTVarIO 10 <*> newTVarIO 0 <*> newTVarIO 0
    payment <- start (atomically (payAll a [(b, 6), (c, 6)]))
    early <- isWaiting payment
    before <- traverse readTVarIO [a, b, c]
    atomically (deposit a 2)
    result payment
    after <- traverse readTVarIO [a, b, c]
    (early, before, after) `shouldBe` (True, [10, 0, 0], [0, 6, 6])
  it "total adds up all the balances" $ do
    accounts <- traverse newTVarIO [1, 20, 300]
    atomically (total accounts) >>= (`shouldBe` 321)
  it "nobody ever sees money that's on its way" $ do
    accounts <- replicateM 3 (newTVarIO 100)
    transfers <- forM (zip accounts (drop 1 (cycle accounts))) $ \(from, to) ->
      start (replicateM_ 100 (atomically (transfer from to 1)))
    totals <- replicateM 200 (atomically (total accounts))
    mapM_ result transfers
    end <- atomically (total accounts)
    filter (/= 300) (end : totals) `shouldBe` []
