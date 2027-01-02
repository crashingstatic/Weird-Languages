{-# LANGUAGE GADTs #-}

module A08.Ex05TypedTerms where

import A02.Ex08Expressions (ArithOp (..), RelOp (..), arith, rel)

-- | A term that gives an `a`. Some of these constructors promise too much: for now,
-- `Number 5` can be a `Term Bool`. Fix their types.
data Term a where
  Number :: Int -> Term a
  Truth :: Bool -> Term a
  Input :: Term a -- a number that we don't know yet
  Math :: ArithOp -> Term Int -> Term Int -> Term a
  Compare :: RelOp -> Term Int -> Term Int -> Term a
  Choose :: Term Bool -> Term a -> Term a -> Term a

deriving instance Eq (Term a)

deriving instance Show (Term a)

-- | The value of a term, for this input. `Choose` picks its second part if the first is
-- true, and its third part if not.
value :: Int -> Term a -> a
value input term = _

-- | Work out the parts that don't need the input: `Math` or `Compare` on two numbers, and
-- `Choose` on a known truth value. Simplifies the inner parts first.
simplify :: Term a -> Term a
simplify term = _
