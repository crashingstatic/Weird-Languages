module A02.Ex08Expressions where

import A01.Ex10Store (Name, Store, readVar)

-- Later aspects and the capstone import this module, so keep these types as they are.

data ArithOp = Add | Sub | Mul
  deriving (Eq, Show, Enum, Bounded)

-- | Less than, less than or equal, equal, not equal.
data RelOp = Lt | Le | Eq | Ne
  deriving (Eq, Show, Enum, Bounded)

data Expr
  = Lit Int
  | Var Name
  | Arith ArithOp Expr Expr
  deriving (Eq, Show)

data Cond = Rel RelOp Expr Expr
  deriving (Eq, Show)

-- | What can go wrong while a program runs.
data Fault
  = Unbound Name
  | AssertFailed Cond -- used from exercise 09 on
  deriving (Eq, Show)

-- An operator is data, and this is its meaning. Keeping the two apart lets later aspects
-- give the same operators other meanings.

arith :: ArithOp -> Int -> Int -> Int
arith Add = (+)
arith Sub = (-)
arith Mul = (*)

rel :: RelOp -> Int -> Int -> Bool
rel Lt = (<)
rel Le = (<=)
rel Eq = (==)
rel Ne = (/=)

evalExpr :: Store Int -> Expr -> Either Fault Int
evalExpr _ (Lit n) = Right n
evalExpr store (Var name) = case readVar name store of
  Nothing -> Left (Unbound name)
  Just n -> Right n
evalExpr store (Arith op a b) = both (arith op) (evalExpr store a) (evalExpr store b)

evalCond :: Store Int -> Cond -> Either Fault Bool
evalCond store (Rel op a b) = both (rel op) (evalExpr store a) (evalExpr store b)

-- | Combine two results, or pass on the first fault.
both :: (a -> b -> c) -> Either Fault a -> Either Fault b -> Either Fault c
both _ (Left fault) _ = Left fault
both _ _ (Left fault) = Left fault
both f (Right a) (Right b) = Right (f a b)

-- The opposite of a condition is another condition, so the language never needs a Not.

opposite :: Cond -> Cond
opposite (Rel Lt a b) = Rel Le b a
opposite (Rel Le a b) = Rel Lt b a
opposite (Rel Eq a b) = Rel Ne a b
opposite (Rel Ne a b) = Rel Eq a b
