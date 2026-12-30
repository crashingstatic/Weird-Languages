module A06.Ex05OneTraverse where

import A02.Ex06ValidPortsOnly (Port, makePort)
import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex05FoldTheTree ()
import A04.Ex06MapTheTree ()
import A06.Ex04StateFromScratch (State, get, put, runState)

-- | Do something for every answer, from left to right, and keep the shape of the tree.
instance Traversable Tree where
  traverse = _

-- Write the rest with traverse.

-- | Turn numbers into ports. One bad number spoils it.
allPorts :: [Int] -> Maybe [Port]
allPorts = _

-- | Look up every name. If any is missing, say which one came first.
lookupAll :: [(String, a)] -> [String] -> Either String [a]
lookupAll table = _

-- | Number everything in a list, a tree or another structure, starting from a number.
numberedFrom :: Traversable t => Int -> t a -> t (Int, a)
numberedFrom start items = _

-- | Read every file, in order, and give their total length. The first argument reads one.
totalLength :: (FilePath -> IO String) -> [FilePath] -> IO Int
totalLength readOne paths = _
