{-# LANGUAGE TypeFamilies #-}

module A07.Ex07Machine where

import A01.Ex10Store (Name)
import A02.Ex08Expressions (Cond (..), Expr (..))
import A02.Ex09Statements (Stmt (..))
import A04.Ex09NumbersOrRanges (Domain (..))
import Control.Monad (unless, when)
import Data.Kind (Type)

-- Later exercises and the capstone import this module, so keep this class as it is.

-- | Something that can run your language. It decides what a value is, and what it means to
-- read, write, choose and crash.
class (Monad m, Domain (Value m)) => Machine m where
  -- | What this machine's variables hold. Each machine picks its own type.
  type Value m :: Type

  getVar :: Name -> m (Value m)
  setVar :: Name -> Value m -> m ()

  -- | Is this condition true? Gets the condition as it was written, and the values of its
  -- two sides.
  branch :: Cond -> Value m -> Value m -> m Bool

  -- | An assert with this condition failed.
  crash :: Cond -> m ()

-- | The value of an expression.
evaluate :: Machine m => Expr -> m (Value m)
evaluate e = _

-- | Run some statements.
exec :: Machine m => [Stmt] -> m ()
exec statements = _
