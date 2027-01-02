module A01.Ex08RunLength where

-- The fold hands `add` the runs of the REST of the list, already finished. The only
-- question left is whether this item extends the first run or starts a new one.

encode :: Eq a => [a] -> [(Int, a)]
encode = foldr add []
  where
    add x ((count, y) : runs) | x == y = (count + 1, y) : runs
    add x runs = (1, x) : runs

decode :: [(Int, a)] -> [a]
decode = concatMap expand
  where
    expand (count, x) = replicate count x
