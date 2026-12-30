module A06.Ex07SearchAnyOrder where

import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex06MapTheTree ()
import Control.Applicative (Alternative (..))
import Control.Monad (ap, guard)

-- Later aspects and the capstone use these instances.

instance Applicative Tree where
  pure a = Leaf a
  (<*>) = ap

-- An answer is replaced by the tree of everything that can follow it. A list has to put
-- those into one line, and then the first endless branch hides all the others. A tree
-- keeps them side by side.

-- | Go on from every answer. The rest of the tree keeps its shape.
instance Monad Tree where
  Leaf a >>= next = next a
  Fork left right >>= next = Fork (left >>= next) (right >>= next)
  Dead >>= _ = Dead

-- | `empty` is no answer. `a <|> b` is a choice between a and b.
instance Alternative Tree where
  empty = Dead
  a <|> b = Fork a b

-- | Every number from n up. The tree is endless.
from :: Int -> Tree Int
from n = pure n <|> from (n + 1)

-- This says what a triple is. It doesn't say where to look first. That's decided later, by
-- whoever calls bfs or dfs.

-- | Every (a, b, c) with a <= b <= c and a * a + b * b == c * c.
triples :: Tree (Int, Int, Int)
triples = do
  a <- from 1
  b <- from a
  c <- from b
  guard (a * a + b * b == c * c)
  pure (a, b, c)
