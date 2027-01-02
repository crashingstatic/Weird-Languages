module A01.Ex10Store where

-- Later aspects import this module, so keep these two types as they are.

-- | The name of a variable.
type Name = String

-- | What each variable holds. `v` is the type of the values.
type Store v = [(Name, v)]

-- TASK: write these functions. PROBLEM.md gives their types.
--   readVar    the value of a variable, if it has one
--   writeVar   the same store, with one variable set to a new value
