module A01.Ex05MyMapFilter where

-- The patterns do what `if`, `first` and `rest` did in Clojure, and GHC warns you if they
-- leave out a case.

-- | Apply a function to every item.
myMap :: (a -> b) -> [a] -> [b]
myMap _ [] = []
myMap f (x : xs) = f x : myMap f xs

-- | Keep the items that pass the test, in their original order.
myFilter :: (a -> Bool) -> [a] -> [a]
myFilter _ [] = []
myFilter test (x : xs)
  | test x = x : myFilter test xs
  | otherwise = myFilter test xs

-- The second equation covers three cases: the first list ends, the second does, or both do.

-- | Combine two lists, item by item, up to the end of the shorter one.
myZipWith :: (a -> b -> c) -> [a] -> [b] -> [c]
myZipWith f (x : xs) (y : ys) = f x y : myZipWith f xs ys
myZipWith _ _ _ = []
