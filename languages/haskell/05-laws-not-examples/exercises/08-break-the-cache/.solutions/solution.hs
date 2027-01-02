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

-- The model is slow and obvious. It's a list with the entry that was used last in front,
-- so "forget the oldest" is just `take`.

simpleCache :: Cache [(Key, Value)]
simpleCache = Cache {empty = [], put = putSimple, get = getSimple}
  where
    putSimple key value entries = take capacity ((key, value) : without key entries)
    getSimple key entries = case lookup key entries of
      Just value -> (Just value, (key, value) : without key entries)
      Nothing -> (Nothing, entries)
    without key = filter ((/= key) . fst)

-- Only the answers are compared. What a cache keeps inside is its own business.

answers :: Cache c -> [Op] -> [Maybe Value]
answers cache = go (empty cache)
  where
    go _ [] = []
    go state (Put key value : ops) = go (put cache key value state) ops
    go state (Get key : ops) = case get cache key state of
      (answer, state') -> answer : go state' ops

agrees :: Cache c -> [Op] -> Bool
agrees cache ops = answers cache ops == answers simpleCache ops

-- Writing a key again should count as using it, and here it doesn't. So key 1 is thrown out
-- as the oldest entry, right after it was written.

culprit :: [Op]
culprit = [Put 1 'a', Put 2 'a', Put 1 'a', Put 3 'a', Get 1]
