{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A05.Ex08BreakTheCache
import LawKit
import TestKit

main :: IO ()
main = exercise $ do
  it "simpleCache remembers what was put in" $ using simpleCache [Put 1 'a', Get 1, Get 2] `shouldBe` [Just 'a', Nothing]
  it "a new value replaces the old one" $ using simpleCache [Put 1 'a', Put 1 'b', Get 1] `shouldBe` [Just 'b']
  it "simpleCache forgets the oldest of three entries" $
    using simpleCache [Put 1 'a', Put 2 'b', Put 3 'c', Get 1, Get 2, Get 3] `shouldBe` [Nothing, Just 'b', Just 'c']
  it "reading an entry counts as using it" $
    using simpleCache [Put 1 'a', Put 2 'b', Get 1, Put 3 'c', Get 1, Get 2] `shouldBe` [Just 'a', Just 'a', Nothing]
  it "simpleCache agrees with a correct cache" $ holds (\ops -> using simpleCache ops == using correct ops)
  it "answers gives the result of each Get, in order" $
    answers correct [Get 1, Put 1 'a', Get 1, Put 2 'b', Put 3 'c', Get 1, Get 3] `shouldBe` [Nothing, Just 'a', Nothing, Just 'c']
  it "agrees accepts a correct cache" $ accepts (agrees correct)
  it "agrees catches the bug in clockedCache" $ rejects (agrees clockedCache)
  it "agrees catches a cache that ignores reads when it picks the oldest" $
    rejects (agrees correct {get = \key entries -> (lookup key entries, entries)})
  it "agrees catches a cache that keeps too much" $
    rejects (agrees correct {put = \key value entries -> take 3 ((key, value) : without key entries)})
  it "agrees catches a cache that never forgets a value" $
    rejects (agrees correct {put = \key value entries -> take capacity (entries ++ [(key, value)])})
  it "culprit gives a wrong answer in clockedCache" $ (using clockedCache culprit == using correct culprit) `shouldBe` False
  it "culprit is as short as possible" $ length culprit `shouldBe` 5
  where
    accepts, rejects :: ([Op] -> Bool) -> Expectation
    accepts = holds
    rejects = catchesABug
    using cache = go (empty cache)
      where
        go _ [] = []
        go state (Put key value : ops) = go (put cache key value state) ops
        go state (Get key : ops) = let (answer, state') = get cache key state in answer : go state' ops
    without key = filter ((/= key) . fst)
    correct =
      Cache
        { empty = [],
          put = \key value entries -> take capacity ((key, value) : without key entries),
          get = \key entries -> case lookup key entries of
            Just value -> (Just value, (key, value) : without key entries)
            Nothing -> (Nothing, entries)
        }
