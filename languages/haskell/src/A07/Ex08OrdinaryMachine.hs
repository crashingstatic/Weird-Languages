{-# LANGUAGE TypeFamilies #-}

module A07.Ex08OrdinaryMachine where

import A01.Ex10Store (Store, readVar, writeVar)
import A02.Ex08Expressions (Cond (..), Fault (..), rel)
import A02.Ex09Statements (Stmt (..))
import A04.Ex09NumbersOrRanges ()
import A07.Ex07Machine (Machine (..), exec)
import Control.Monad.State (StateT, execStateT, gets, lift, modify)

-- | Steps that have a store of numbers, and can stop with a fault.
type Ordinary = StateT (Store Int) (Either Fault)

-- TASK: write this instance.

instance Machine Ordinary where
  type Value Ordinary = Int
  getVar = _
  setVar = _
  branch = _
  crash = _

-- TASK: write this function. PROBLEM.md gives its type.
--   runOrdinary   run some statements from a store
