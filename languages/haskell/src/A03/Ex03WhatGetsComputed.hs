module A03.Ex03WhatGetsComputed where

-- | An `if` that you wrote yourself.
myIf :: Bool -> a -> a -> a
myIf True yes _ = yes
myIf False _ no = _

-- | Is every item True? It stops at the first False.
allTrue :: [Bool] -> Bool
allTrue [] = True
allTrue (x : rest) = _

-- | What percentage of the total is this part? If the total is 0, the answer is 0.
percent :: Int -> Int -> Int
percent part total = myIf (total == 0) 0 _
