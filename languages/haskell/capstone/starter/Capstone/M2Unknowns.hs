{-# LANGUAGE TypeFamilies #-}

module Capstone.M2Unknowns where

import A01.Ex10Store (Store, readVar, writeVar)
import A02.Ex08Expressions (Cond (..), Expr (..), opposite, rel)
import A02.Ex09Statements (Stmt)
import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex10Unknowns ()
import A06.Ex07SearchAnyOrder ()
import A07.Ex07Machine (Machine (..), exec)
import Control.Monad.Except (ExceptT, runExceptT, throwError)
import Control.Monad.State (StateT, get, gets, lift, modify, put, runStateT)

-- | How far one path through a program has got.
data World = World
  { -- | What each variable holds, as a formula of the inputs.
    store :: Store Expr,
    -- | What must be true of the inputs to get here, in order.
    assumed :: [Cond],
    -- | Can these conditions all be true together? Ask this before you assume another one.
    -- Milestone 5 gives a real answer. Until then it's always yes.
    possible :: [Cond] -> Bool
  }

-- TASK: write a machine whose values are formulas, and whose branches go both ways when the
-- answer isn't known. The README says exactly what each branch must do.

-- | Every way that these statements can go, from this world. Each gives the assert that
-- failed, if one did, and the world at the end.
explore :: [Stmt] -> World -> Tree (Maybe Cond, World)
explore statements world = _
