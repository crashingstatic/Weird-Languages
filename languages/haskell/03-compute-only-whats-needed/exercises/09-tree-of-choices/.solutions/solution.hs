module A03.Ex09TreeOfChoices where

-- Later aspects and the capstone import this module, so keep these types as they are.

-- | Every way that a series of choices can turn out.
data Tree a
  = Leaf a -- an answer
  | Fork (Tree a) (Tree a) -- a choice
  | Dead -- no answer this way
  deriving (Eq, Show)

-- | What to do next, when a tree is built one step at a time from a state.
data Step s a
  = Answer a
  | Split s s
  | NoAnswer
  deriving (Eq, Show)

-- The tree says what the possibilities are. These functions say how to look at them.
-- Neither knows about the other, and the tree can be endless.

dfs :: Tree a -> [a]
dfs (Leaf a) = [a]
dfs (Fork left right) = dfs left ++ dfs right
dfs Dead = []

-- One level at a time: the answers on this level, then everything one choice further down.

bfs :: Tree a -> [a]
bfs tree = go [tree]
  where
    go [] = []
    go level = concatMap answer level ++ go (concatMap below level)
    answer (Leaf a) = [a]
    answer _ = []
    below (Fork left right) = [left, right]
    below _ = []

cutoff :: Int -> Tree a -> Tree a
cutoff depth (Fork left right)
  | depth <= 0 = Dead
  | otherwise = Fork (cutoff (depth - 1) left) (cutoff (depth - 1) right)
cutoff _ tree = tree

unfoldTree :: (s -> Step s a) -> s -> Tree a
unfoldTree step state = case step state of
  Answer a -> Leaf a
  Split left right -> Fork (unfoldTree step left) (unfoldTree step right)
  NoAnswer -> Dead
