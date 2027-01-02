module A06.Ex09ParseExpressions where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..))
import A06.Ex08ParserCore (Parser, name, number, symbol)
import Control.Applicative (many, (<|>))

-- TASK: write these. PROBLEM.md gives the grammar.
--   chainLeft    items with operators between them, grouped from the left
--   expression   an expression
--   condition    two expressions with a comparison between them
