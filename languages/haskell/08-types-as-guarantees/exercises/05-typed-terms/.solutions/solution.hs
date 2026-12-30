{-# LANGUAGE GADTs #-}

module A08.Ex05TypedTerms where

import A02.Ex08Expressions (ArithOp (..), RelOp (..), arith, rel)

-- | A term that gives an `a`.
data Term a where
  Number :: Int -> Term Int
  Truth :: Bool -> Term Bool
  Input :: Term Int -- a number that we don't know yet
  Math :: ArithOp -> Term Int -> Term Int -> Term Int
  Compare :: RelOp -> Term Int -> Term Int -> Term Bool
  Choose :: Term Bool -> Term a -> Term a -> Term a

deriving instance Eq (Term a)

deriving instance Show (Term a)

-- The first line gives an Int and the second a Bool, from the same function. When GHC sees
-- that the term is a `Number`, it learns that `a` is Int, just for that line.

-- | The value of a term, for this input. `Choose` picks its second part if the first is
-- true, and its third part if not.
value :: Int -> Term a -> a
value _ (Number n) = n
value _ (Truth b) = b
value input Input = input
value input (Math op x y) = arith op (value input x) (value input y)
value input (Compare op x y) = rel op (value input x) (value input y)
value input (Choose c yes no) = if value input c then value input yes else value input no

-- The type says that a simpler term still gives the same type. Turning a comparison into a
-- `Number` wouldn't compile.

-- | Work out the parts that don't need the input: `Math` or `Compare` on two numbers, and
-- `Choose` on a known truth value. Simplifies the inner parts first.
simplify :: Term a -> Term a
simplify (Math op x y) = case (simplify x, simplify y) of
  (Number m, Number n) -> Number (arith op m n)
  (x', y') -> Math op x' y'
simplify (Compare op x y) = case (simplify x, simplify y) of
  (Number m, Number n) -> Truth (rel op m n)
  (x', y') -> Compare op x' y'
simplify (Choose c yes no) = case simplify c of
  Truth True -> simplify yes
  Truth False -> simplify no
  c' -> Choose c' (simplify yes) (simplify no)
simplify term = term
