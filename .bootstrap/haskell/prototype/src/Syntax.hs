-- | Aspect 02, exercises 08-10. The toy language, a direct interpreter, and a simplifier.
module Syntax where

import Store

data ArithOp = Add | Sub | Mul deriving (Eq, Show, Enum, Bounded)
data RelOp = Lt | Le | Eq | Ne deriving (Eq, Show, Enum, Bounded)

data Expr = Lit Int | Var Name | Arith ArithOp Expr Expr deriving (Eq, Show)
data Cond = Rel RelOp Expr Expr deriving (Eq, Show)

data Stmt
  = Name := Expr
  | If Cond [Stmt] [Stmt]
  | While Cond [Stmt]
  | Assert Cond
  deriving (Eq, Show)

data Program = Program { inputs :: [Name], body :: [Stmt] } deriving (Eq, Show)

data Fault = Unbound Name | AssertFailed Cond deriving (Eq, Show)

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
evalExpr s (Var x) = maybe (Left (Unbound x)) Right (readVar x s)
evalExpr s (Arith op a b) = arith op <$> evalExpr s a <*> evalExpr s b

run :: [Stmt] -> Store Int -> Either Fault (Store Int)
run [] s = Right s
run (st : rest) s = case st of
  x := e -> evalExpr s e >>= \v -> run rest (writeVar x v s)
  If c t e -> test c >>= \b -> run ((if b then t else e) ++ rest) s
  While c b -> test c >>= \go -> run (if go then b ++ st : rest else rest) s
  Assert c -> test c >>= \ok -> if ok then run rest s else Left (AssertFailed c)
  where test (Rel op a b) = rel op <$> evalExpr s a <*> evalExpr s b

-- | The opposite condition. Every condition has one, so no `Not` is needed.
opposite :: Cond -> Cond
opposite (Rel op a b) = case op of
  Lt -> Rel Le b a
  Le -> Rel Lt b a
  Eq -> Rel Ne a b
  Ne -> Rel Eq a b

simplify :: Expr -> Expr
simplify (Arith op a b) = case (op, simplify a, simplify b) of
  (_, Lit x, Lit y) -> Lit (arith op x y)
  (Add, x, Lit 0) -> x
  (Add, Lit 0, y) -> y
  (Sub, x, Lit 0) -> x
  (Mul, x, Lit 1) -> x
  (Mul, Lit 1, y) -> y
  (Mul, _, Lit 0) -> Lit 0
  (Mul, Lit 0, _) -> Lit 0
  (_, x, y) -> Arith op x y
simplify e = e
