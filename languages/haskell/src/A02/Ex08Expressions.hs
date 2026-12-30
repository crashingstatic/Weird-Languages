module A02.Ex08Expressions where

import A01.Ex10Store (Name, Store, readVar)

-- Later aspects and the capstone import this module, so keep these types as they are.

data ArithOp = Add | Sub | Mul
  deriving (Eq, Show, Enum, Bounded)

-- | Less than, less than or equal, equal, not equal.
data RelOp = Lt | Le | Eq | Ne
  deriving (Eq, Show, Enum, Bounded)

data Expr
  = Lit Int
  | Var Name
  | Arith ArithOp Expr Expr
  deriving (Eq, Show)

data Cond = Rel RelOp Expr Expr
  deriving (Eq, Show)

-- | What can go wrong while a program runs.
data Fault
  = Unbound Name
  | AssertFailed Cond -- used from exercise 09 on
  deriving (Eq, Show)

-- TASK: write these functions. PROBLEM.md gives their types.
--   arith       what an ArithOp does to two numbers
--   rel         what a RelOp says about two numbers
--   evalExpr    the value of an expression
--   evalCond    whether a condition holds
--   opposite    the condition that holds exactly when this one doesn't
