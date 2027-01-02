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
evaluate (Lit n) = pure (number n)
evaluate (Var name) = getVar name
evaluate (Arith op a b) = combine op <$> evaluate a <*> evaluate b

-- This is the last interpreter you'll write for this language. Everything it doesn't know
-- (what a value is, where variables live, what happens when an assert fails) is a function
-- of the class, so a new meaning is a new instance.

-- | Run some statements.
exec :: Machine m => [Stmt] -> m ()
exec = mapM_ step
  where
    step statement = case statement of
      name := e -> evaluate e >>= setVar name
      If c yes no -> do
        answer <- decide c
        exec (if answer then yes else no)
      While c block -> do
        answer <- decide c
        when answer (exec block >> step statement)
      Assert c -> do
        answer <- decide c
        unless answer (crash c)
    decide c@(Rel _ a b) = do
      x <- evaluate a
      y <- evaluate b
      branch c x y
