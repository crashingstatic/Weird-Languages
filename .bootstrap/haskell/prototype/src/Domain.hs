-- | Aspect 04, exercises 08-10. One evaluator, three meanings.
module Domain where

import Data.List (intercalate)
import Store
import Syntax

class Domain v where
  lit :: Int -> v
  op2 :: ArithOp -> v -> v -> v

evalIn :: Domain v => (Name -> Maybe v) -> Expr -> Maybe v
evalIn _ (Lit n) = Just (lit n)
evalIn env (Var x) = env x
evalIn env (Arith op a b) = op2 op <$> evalIn env a <*> evalIn env b

instance Domain Int where lit = id; op2 = arith

data Interval = Interval { lo :: Int, hi :: Int } deriving (Eq, Show)

instance Domain Interval where
  lit n = Interval n n
  op2 Add (Interval a b) (Interval c d) = Interval (a + c) (b + d)
  op2 Sub (Interval a b) (Interval c d) = Interval (a - d) (b - c)
  op2 Mul (Interval a b) (Interval c d) = Interval (minimum ps) (maximum ps)
    where ps = [a * c, a * d, b * c, b * d]

-- | Expressions are values too: running with them is symbolic execution.
instance Domain Expr where lit = Lit; op2 op a b = simplify (Arith op a b)

class Render a where render :: a -> String
instance Render ArithOp where render op = case op of Add -> "+"; Sub -> "-"; Mul -> "*"
instance Render RelOp where render op = case op of Lt -> "<"; Le -> "<="; Eq -> "=="; Ne -> "!="
instance Render Expr where
  render = go (0 :: Int) where
    go _ (Lit n) | n < 0 = "(" ++ show n ++ ")"
                 | otherwise = show n
    go _ (Var x) = x
    go p (Arith op a b) = paren (p > q) (go q a ++ " " ++ render op ++ " " ++ go (q + 1) b)
      where q = if op == Mul then 1 else 0
    paren b s = if b then "(" ++ s ++ ")" else s
instance Render Cond where render (Rel op a b) = unwords [render a, render op, render b]
instance Render Stmt where
  render st = case st of
    x := e -> x ++ " = " ++ render e ++ ";"
    If c t e -> "if (" ++ render c ++ ") " ++ block t ++ (if null e then "" else " else " ++ block e)
    While c b -> "while (" ++ render c ++ ") " ++ block b
    Assert c -> "assert(" ++ render c ++ ");"
    where block ss = "{ " ++ concatMap ((++ " ") . render) ss ++ "}"
instance Render Program where
  render (Program ins ss) = "input " ++ intercalate ", " ins ++ ";\n" ++ unlines (map render ss)
