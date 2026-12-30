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

-- Three effects, from the bottom up: a tree of choices, the decisions made on this path,
-- and a way to stop at a failed assert.

type Exploring = ExceptT Cond (StateT [Decision] Tree)

-- A branch is a fork in the tree. >>= for Tree puts the rest of the program at the end of
-- both sides, so exec, which knows nothing about trees, runs it twice.

instance Machine Exploring where
  type Value Exploring = Unknown
  getVar _ = pure Unknown
  setVar _ _ = pure ()
  branch c _ _ = do
    answer <- lift (lift (Fork (Leaf True) (Leaf False)))
    modify (++ [(c, answer)])
    pure answer
  crash = throwError

paths :: Program -> Tree Path
paths program = fmap path (runStateT (runExceptT (exec (body program) :: Exploring ())) [])
  where
    path (Left c, made) = Path {decisions = made, crashed = Just c}
    path (Right (), made) = Path {decisions = made, crashed = Nothing}
