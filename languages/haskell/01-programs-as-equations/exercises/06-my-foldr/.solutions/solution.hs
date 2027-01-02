module A01.Ex06MyFoldr where

-- | Replace every `:` in a list with a function, and the final `[]` with a value.
myFoldr :: (a -> b -> b) -> b -> [a] -> b
myFoldr _ end [] = end
myFoldr f end (x : xs) = f x (myFoldr f end xs)

-- `reduce` starts at the front, with the value that you give it: ((0 - 10) - 3) - 2. This
-- one puts that value where the list ends: 10 - (3 - (2 - 0)).

-- The recursion is written once, above. What's left below is only what makes each
-- function different: how one item joins the answer for the rest.

-- | Apply a function to every item.
mapByFold :: (a -> b) -> [a] -> [b]
mapByFold f = myFoldr (\x rest -> f x : rest) []

-- | Keep the items that pass the test.
filterByFold :: (a -> Bool) -> [a] -> [a]
filterByFold test = myFoldr keep []
  where
    keep x rest = if test x then x : rest else rest

-- At the first item that fails, this ignores the answer for the rest, so nothing after it
-- counts. `reduce` only has the answer for what came before. To stop early, it needs help,
-- which Clojure calls `reduced`.

-- | Keep the items up to the first one that fails the test.
takeWhileByFold :: (a -> Bool) -> [a] -> [a]
takeWhileByFold test = myFoldr (\x rest -> if test x then x : rest else []) []
