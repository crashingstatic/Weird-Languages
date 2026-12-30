module A03.Ex03WhatGetsComputed where

-- An argument is a promise to compute something. A function that ignores one never makes
-- it happen. That's why `if` and `&&` don't have to be built into the language.

-- | An `if` that you wrote yourself.
myIf :: Bool -> a -> a -> a
myIf True yes _ = yes
myIf False _ no = no

-- | Is every item True? It stops at the first False.
allTrue :: [Bool] -> Bool
allTrue [] = True
allTrue (x : rest) = x && allTrue rest

-- | What percentage of the total is this part? If the total is 0, the answer is 0.
percent :: Int -> Int -> Int
percent part total = myIf (total == 0) 0 (100 * part `div` total)
