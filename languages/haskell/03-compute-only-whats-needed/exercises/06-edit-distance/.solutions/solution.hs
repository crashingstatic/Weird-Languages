module A03.Ex06EditDistance where

import Data.Array (listArray, (!))

-- | The fewest edits that turn one text into the other. An edit adds, removes or replaces
-- one character.
distance :: String -> String -> Int
distance a b = table ! (rows, columns)
  where
    rows = length a
    columns = length b
    as = listArray (1, rows) a
    bs = listArray (1, columns) b

    -- Every cell is described at once, and no order is given. Asking for the last cell
    -- makes the others happen, each of them once.
    table = listArray ((0, 0), (rows, columns)) [cell i j | i <- [0 .. rows], j <- [0 .. columns]]

    cell i 0 = i
    cell 0 j = j
    cell i j
      | as ! i == bs ! j = table ! (i - 1, j - 1)
      | otherwise = 1 + minimum [table ! (i - 1, j), table ! (i, j - 1), table ! (i - 1, j - 1)]
