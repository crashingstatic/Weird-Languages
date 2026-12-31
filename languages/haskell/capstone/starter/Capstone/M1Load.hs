module Capstone.M1Load where

import A01.Ex10Store (Name)
import A02.Ex08Expressions (Cond (..), Expr (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A06.Ex10ParsePrograms (parseProgram)

-- | Why a text can't be loaded.
data Problem
  = NotAProgram
  | Unassigned Name -- this variable may be read before it has a value
  deriving (Eq, Show)

-- | Read a program, and check that it can never read a variable that has no value yet. If it
-- can, the answer names the first such variable in the text.
load :: String -> Either Problem Program
load text = _
