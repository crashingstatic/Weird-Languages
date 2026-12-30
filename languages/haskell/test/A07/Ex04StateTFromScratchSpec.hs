module Main (main) where

import A07.Ex04StateTFromScratch
import Data.IORef
import TestKit

main :: IO ()
main = exercise $ do
  it "pure leaves the state alone" $ runStateT (pure 'x') 5 `shouldBe` Just ('x', 5 :: Int)
  it "get and put" $ runStateT (get >>= \n -> put (n * 2) >> get) 5 `shouldBe` Just (10, 10 :: Int)
  it "steps in a row share the state" $ runStateT (do a <- tick; b <- tick; pure [a, b]) 1 `shouldBe` Just ([1, 2], 3)
  it "on Maybe: a failure underneath ends it" $ runStateT (tick >> lift Nothing >> tick) 1 `shouldBe` Nothing
  it "on Maybe: lift leaves the state alone" $ runStateT (tick >> lift (Just 'k')) 1 `shouldBe` Just ('k', 2)
  it "on a list: every possibility has its own state" $
    runStateT (do n <- lift [10, 20]; s <- get; put (s + n); pure (s * n)) 1 `shouldBe` [(10, 11), (20, 21 :: Int)]
  it "on Either: the message comes through" $ runStateT (put 1 >> lift (Left "no") >> get) 0 `shouldBe` (Left "no" :: Either String (Int, Int))
  it "on IO: things happen once, in order" $ do
    seen <- newIORef []
    let note text = lift (modifyIORef seen (++ [text]))
    result <- runStateT (note "a" >> put 'z' >> note "b" >> get) 'y'
    notes <- readIORef seen
    (result, notes) `shouldBe` (('z', 'z'), ["a", "b" :: String])
  it "two levels, each with its own state" $
    runStateT (runStateT (do lift (put 'b'); n <- get; put (n + 1); lift get) 1) 'a' `shouldBe` Just (('b', 2 :: Int), 'b')
  where
    tick = do
      n <- get
      put (n + 1)
      pure n :: StateT Int Maybe Int
