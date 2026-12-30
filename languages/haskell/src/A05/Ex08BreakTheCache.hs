module A05.Ex08BreakTheCache where

import qualified Data.Map as Map
import Test.QuickCheck

type Key = Int

type Value = Char

-- | What a cache can do. `c` is whatever the cache keeps inside.
data Cache c = Cache
  { empty :: c,
    put :: Key -> Value -> c -> c,
    get :: Key -> c -> (Maybe Value, c) -- the value, and the cache afterwards
  }

data Op = Put Key Value | Get Key
  deriving (Eq, Show)

-- | A random operation. There are only four keys, so that they meet each other often.
instance Arbitrary Op where
  arbitrary = oneof [Put <$> key <*> elements "abc", Get <$> key]
    where
      key = choose (1, 4)

-- | How many entries a cache keeps.
capacity :: Int
capacity = 2

-- The cache you're testing. It keeps the two entries that were used last, and it has a bug.
-- Don't change it.

-- | The time, and each key with its value and the time it was last used.
data Clocked = Clocked Int (Map.Map Key (Value, Int))

clockedCache :: Cache Clocked
clockedCache = Cache {empty = Clocked 0 Map.empty, put = putClocked, get = getClocked}

putClocked :: Key -> Value -> Clocked -> Clocked
putClocked key value (Clocked now entries) = case Map.lookup key entries of
  Just (_, used) -> Clocked (now + 1) (Map.insert key (value, used) entries)
  Nothing -> Clocked (now + 1) (Map.insert key (value, now) (makeRoom entries))

getClocked :: Key -> Clocked -> (Maybe Value, Clocked)
getClocked key (Clocked now entries) = case Map.lookup key entries of
  Just (value, _) -> (Just value, Clocked (now + 1) (Map.insert key (value, now) entries))
  Nothing -> (Nothing, Clocked now entries)

makeRoom :: Map.Map Key (Value, Int) -> Map.Map Key (Value, Int)
makeRoom entries
  | Map.size entries < capacity = entries
  | otherwise = Map.filter (\(_, used) -> used /= oldest) entries
  where
    oldest = minimum (map snd (Map.elems entries))

-- TASK: write these. PROBLEM.md says more.
--   simpleCache   a cache that is too simple to be wrong
--   answers       what each Get in a list of operations gives
--   agrees        does a cache give the same answers as the simple one?
--   culprit       the shortest list of operations that shows the bug
