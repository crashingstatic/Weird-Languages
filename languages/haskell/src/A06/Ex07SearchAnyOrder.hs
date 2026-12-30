module A06.Ex07SearchAnyOrder where

import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex06MapTheTree ()
import Control.Applicative (Alternative (..))
import Control.Monad (ap, guard)

-- Later aspects and the capstone use these instances.

instance Applicative Tree where
  pure a = _
  (<*>) = ap

-- | Go on from every answer. The rest of the tree keeps its shape.
instance Monad Tree where
  tree >>= next = _

-- | `empty` is no answer. `a <|> b` is a choice between a and b.
instance Alternative Tree where
  empty = _
  a <|> b = _

-- | Every number from n up. The tree is endless.
from :: Int -> Tree Int
from n = _

-- | Every (a, b, c) with a <= b <= c and a * a + b * b == c * c.
triples :: Tree (Int, Int, Int)
triples = _
