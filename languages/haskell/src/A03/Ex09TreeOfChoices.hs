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

-- TASK: write these functions. PROBLEM.md gives their types.
--   dfs           every answer, going as deep as possible first
--   bfs           every answer, nearest to the top first
--   cutoff        the same tree, cut off below a number of choices
--   unfoldTree    build a tree from a starting state
