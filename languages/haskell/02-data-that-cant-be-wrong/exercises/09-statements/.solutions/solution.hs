module A02.Ex09Statements where

import A01.Ex10Store (Name, Store, writeVar)
import A02.Ex08Expressions (Cond, Expr, Fault (..), evalCond, evalExpr)

-- Later aspects and the capstone import this module, so keep these types as they are.

data Stmt
  = Name := Expr
  | If Cond [Stmt] [Stmt]
  | While Cond [Stmt]
  | Assert Cond
  deriving (Eq, Show)

-- | The names of a program's inputs, and what it does.
data Program = Program {inputs :: [Name], body :: [Stmt]}
  deriving (Eq, Show)

-- Nothing is modified while this "runs". Each step says which statements are left and
-- what the store is now. A loop is a statement that puts itself back on the list.

run :: [Stmt] -> Store Int -> Either Fault (Store Int)
run [] store = Right store
run (statement : rest) store = case statement of
  name := e -> case evalExpr store e of
    Left fault -> Left fault
    Right value -> run rest (writeVar name value store)
  If c yes no -> decide c (yes ++ rest) (no ++ rest)
  While c block -> decide c (block ++ statement : rest) rest
  Assert c -> case evalCond store c of
    Right False -> Left (AssertFailed c)
    Right True -> run rest store
    Left fault -> Left fault
  where
    decide c yes no = case evalCond store c of
      Left fault -> Left fault
      Right True -> run yes store
      Right False -> run no store
