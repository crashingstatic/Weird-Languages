module A01.Ex06MyFoldr where

-- | Replace every `:` in a list with a function, and the final `[]` with a value.
myFoldr :: (a -> b -> b) -> b -> [a] -> b
myFoldr = _

-- Write the other three with `myFoldr`. None of them should call itself.

-- | Apply a function to every item.
mapByFold :: (a -> b) -> [a] -> [b]
mapByFold = _

-- | Keep the items that pass the test.
filterByFold :: (a -> Bool) -> [a] -> [a]
filterByFold = _

-- | Keep the items up to the first one that fails the test.
takeWhileByFold :: (a -> Bool) -> [a] -> [a]
takeWhileByFold = _
