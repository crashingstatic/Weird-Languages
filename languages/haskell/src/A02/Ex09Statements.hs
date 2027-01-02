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

-- TASK: write this function. PROBLEM.md gives its type.
--   run    run some statements, starting from a store
