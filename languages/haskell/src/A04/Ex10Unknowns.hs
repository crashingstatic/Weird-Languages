module A04.Ex10Unknowns where

import A01.Ex10Store (Name, Store, writeVar)
import A02.Ex08Expressions (Expr (..), Fault)
import A02.Ex10Simplify (simplify)
import A04.Ex09NumbersOrRanges (Domain (..), evalIn)

-- TASK: write this instance.

instance Domain Expr where
  number = _
  combine = _

-- TASK: write these functions. PROBLEM.md gives their types.
--   unknowns     a store in which each name stands for itself
--   assignAll    run some assignments, in any Domain
