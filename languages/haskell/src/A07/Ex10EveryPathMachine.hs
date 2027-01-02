{-# LANGUAGE TypeFamilies #-}

module A07.Ex10EveryPathMachine where

import A02.Ex08Expressions (Cond)
import A02.Ex09Statements (Program (..))
import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex09NumbersOrRanges (Domain (..))
import A06.Ex07SearchAnyOrder ()
import A07.Ex07Machine (Machine (..), exec)
import A07.Ex09CoverageMachine (Decision)
import Control.Monad.Except (ExceptT, runExceptT, throwError)
import Control.Monad.State (StateT, lift, modify, runStateT)

-- | One way through a program: what was decided, in order, and the assert that failed at
-- the end, if one did.
data Path = Path {decisions :: [Decision], crashed :: Maybe Cond}
  deriving (Eq, Show)

-- | The value of everything. This machine doesn't keep track of numbers.
data Unknown = Unknown
  deriving (Eq, Show)

instance Domain Unknown where
  number _ = Unknown
  combine _ _ _ = Unknown

-- TASK: write a machine whose branches go both ways, and this. PROBLEM.md says more.
--   paths   every path through a program, as a tree
