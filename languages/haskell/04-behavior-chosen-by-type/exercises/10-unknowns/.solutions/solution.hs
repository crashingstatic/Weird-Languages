module A04.Ex10Unknowns where

import A01.Ex10Store (Name, Store, writeVar)
import A02.Ex08Expressions (Expr (..), Fault)
import A02.Ex10Simplify (simplify)
import A04.Ex09NumbersOrRanges (Domain (..), evalIn)

-- Arithmetic on formulas doesn't compute anything. It writes the formula down.

instance Domain Expr where
  number = Lit
  combine op a b = simplify (Arith op a b)

unknowns :: [Name] -> Store Expr
unknowns = foldr (\name store -> writeVar name (Var name) store) []

assignAll :: Domain v => [(Name, Expr)] -> Store v -> Either Fault (Store v)
assignAll [] store = Right store
assignAll ((name, e) : rest) store = case evalIn store e of
  Left fault -> Left fault
  Right value -> assignAll rest (writeVar name value store)
