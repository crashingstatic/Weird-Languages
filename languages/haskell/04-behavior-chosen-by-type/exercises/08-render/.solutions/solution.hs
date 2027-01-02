module A04.Ex08Render where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import Data.List (intercalate)

-- Later aspects and the capstone import this module, so keep this class as it is.

-- | Types that can be written as source text.
class Render a where
  render :: a -> String

instance Render ArithOp where
  render Add = "+"
  render Sub = "-"
  render Mul = "*"

instance Render RelOp where
  render Lt = "<"
  render Le = "<="
  render Eq = "=="
  render Ne = "!="

-- Each operator has a level: 1 for + and -, 2 for *. An expression is told the lowest level
-- that can stand in its place without parentheses. On the right that's one higher, because
-- operators of the same level are read from left to right.

instance Render Expr where
  render = go 0
    where
      go :: Int -> Expr -> String
      go _ (Lit n)
        | n < 0 = parens (show n)
        | otherwise = show n
      go _ (Var name) = name
      go lowest (Arith op a b)
        | level op < lowest = parens text
        | otherwise = text
        where
          text = unwords [go (level op) a, render op, go (level op + 1) b]
      level Mul = 2
      level _ = 1

instance Render Cond where
  render (Rel op a b) = unwords [render a, render op, render b]

instance Render Stmt where
  render = intercalate "\n" . statementLines

instance Render Program where
  render (Program names statements) = intercalate "\n" (inputLine ++ concatMap statementLines statements)
    where
      inputLine = ["input " ++ intercalate ", " names ++ ";" | not (null names)]

-- A list of lines is easier to work with than one long text, because indenting is a map.

statementLines :: Stmt -> [String]
statementLines statement = case statement of
  name := e -> [name ++ " = " ++ render e ++ ";"]
  If c yes [] -> ["if " ++ parens (render c) ++ " {"] ++ block yes ++ ["}"]
  If c yes no -> ["if " ++ parens (render c) ++ " {"] ++ block yes ++ ["} else {"] ++ block no ++ ["}"]
  While c body -> ["while " ++ parens (render c) ++ " {"] ++ block body ++ ["}"]
  Assert c -> ["assert" ++ parens (render c) ++ ";"]
  where
    block = map ("  " ++) . concatMap statementLines

parens :: String -> String
parens text = "(" ++ text ++ ")"
