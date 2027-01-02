module A06.Ex10ParsePrograms where

import A02.Ex08Expressions (Cond (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A06.Ex08ParserCore (Parser (..), keyword, name, symbol, token)
import A06.Ex09ParseExpressions (condition, expression)
import Control.Applicative (many, (<|>))

-- TASK: write these. PROBLEM.md gives the grammar.
--   statement      one statement
--   parseProgram   a whole program, or Nothing if the text isn't one
