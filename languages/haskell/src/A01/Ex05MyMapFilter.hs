module A01.Ex05MyMapFilter where

-- | Apply a function to every item.
myMap :: (a -> b) -> [a] -> [b]
myMap = _

-- | Keep the items that pass the test, in their original order.
myFilter :: (a -> Bool) -> [a] -> [a]
myFilter = _

-- | Combine two lists, item by item, up to the end of the shorter one.
myZipWith :: (a -> b -> c) -> [a] -> [b] -> [c]
myZipWith = _
