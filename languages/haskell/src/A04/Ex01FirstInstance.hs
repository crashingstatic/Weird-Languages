module A04.Ex01FirstInstance where

-- | Major, minor and patch: GHC 9.10.3 is Version 9 10 3.
data Version = Version Int Int Int
  deriving (Eq, Show)

instance Ord Version where
  compare (Version a b c) (Version x y z)
    | a /= x = compare a x
    | b /= y = _
    | otherwise = _

-- | The versions that are older than the one you need.
tooOld :: Version -> [Version] -> [Version]
tooOld needed = filter _
