module A01.Ex06MyFoldr where

-- | Replace every `:` in a list with a function, and the final `[]` with a value.
myFoldr :: (a -> b -> b) -> b -> [a] -> b
myFoldr _ end [] = end
myFoldr f end (x : xs) = f x (myFoldr f end xs)

-- The recursion is written once, above. What's left below is only what makes each
-- function different: how one item joins the answer for the rest.

-- | How many items pass the test?
countByFold :: (a -> Bool) -> [a] -> Int
countByFold test = myFoldr add 0
  where
    add x count = if test x then 1 + count else count

-- | Apply a function to every item.
mapByFold :: (a -> b) -> [a] -> [b]
mapByFold f = myFoldr (\x rest -> f x : rest) []

-- | Keep the items that pass the test.
filterByFold :: (a -> Bool) -> [a] -> [a]
filterByFold test = myFoldr keep []
  where
    keep x rest = if test x then x : rest else rest
