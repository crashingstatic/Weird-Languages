module A06.Ex05OneTraverse where

import A02.Ex06ValidPortsOnly (Port, makePort)
import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex05FoldTheTree ()
import A04.Ex06MapTheTree ()
import A06.Ex04StateFromScratch (State, get, put, runState)

-- | Do something for every answer, from left to right, and keep the shape of the tree.
instance Traversable Tree where
  traverse f (Leaf a) = Leaf <$> f a
  traverse f (Fork left right) = Fork <$> traverse f left <*> traverse f right
  traverse _ Dead = pure Dead

-- traverse says how to visit everything. What happens on the way depends on the type of
-- the function you give it: stop at a failure, say what's wrong, count, or do I/O.

-- | Turn numbers into ports. One bad number spoils it.
allPorts :: [Int] -> Maybe [Port]
allPorts = traverse makePort

-- | Look up every name. If any is missing, say which one came first.
lookupAll :: [(String, a)] -> [String] -> Either String [a]
lookupAll table = traverse find
  where
    find name = maybe (Left name) Right (lookup name table)

-- | Number everything in a list, a tree or another structure, starting from a number.
numberedFrom :: Traversable t => Int -> t a -> t (Int, a)
numberedFrom start items = fst (runState (traverse count items) start)
  where
    count :: a -> State Int (Int, a)
    count a = do
      n <- get
      put (n + 1)
      pure (n, a)

-- | Read every file, in order, and give their total length. The first argument reads one.
totalLength :: (FilePath -> IO String) -> [FilePath] -> IO Int
totalLength readOne paths = do
  texts <- traverse readOne paths
  pure (sum (map length texts))
