module A04.Ex01FirstInstance where

-- | Major, minor and patch: GHC 9.10.3 is Version 9 10 3.
data Version = Version Int Int Int
  deriving (Eq, Show)

-- We write `compare` and nothing else. <, >, max, sort, maximum and every other function
-- that asks for an `Ord` type now works on versions.
--
-- `deriving (Ord)` would have written this instance for you, because it compares fields from
-- left to right. You write your own when that isn't the order you want.

instance Ord Version where
  compare (Version a b c) (Version x y z)
    | a /= x = compare a x
    | b /= y = compare b y
    | otherwise = compare c z

-- | The versions that are older than the one you need.
tooOld :: Version -> [Version] -> [Version]
tooOld needed = filter (< needed)
