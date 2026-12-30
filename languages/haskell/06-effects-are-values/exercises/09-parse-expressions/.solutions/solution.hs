module A06.Ex09ParseExpressions where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..))
import A06.Ex08ParserCore (Parser, name, number, symbol)
import Control.Applicative (many, (<|>))

-- Read all the operators and items first, then group them from the left with a fold.
-- A parser that calls itself first, like "sum = sum - term", would never read anything.

chainLeft :: Parser a -> Parser (a -> a -> a) -> Parser a
chainLeft item operator = do
  first <- item
  others <- many ((,) <$> operator <*> item)
  pure (foldl (\left (op, right) -> op left right) first others)

-- Each level of the grammar is one line. * comes before + because a term is read as a unit
-- before the sum sees it.

expression :: Parser Expr
expression = chainLeft term (Arith Add <$ symbol "+" <|> Arith Sub <$ symbol "-")

term :: Parser Expr
term = chainLeft atom (Arith Mul <$ symbol "*")

atom :: Parser Expr
atom = Lit <$> number <|> Var <$> name <|> symbol "(" *> (negative <|> expression) <* symbol ")"
  where
    negative = Lit . negate <$> (symbol "-" *> number)

-- "<=" is tried before "<", because "<" would accept the first half of it.

condition :: Parser Cond
condition = (\a op b -> Rel op a b) <$> expression <*> comparison <*> expression
  where
    comparison =
      Le <$ symbol "<="
        <|> Lt <$ symbol "<"
        <|> Eq <$ symbol "=="
        <|> Ne <$ symbol "!="
