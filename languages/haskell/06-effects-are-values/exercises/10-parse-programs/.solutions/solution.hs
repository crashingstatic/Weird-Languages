module A06.Ex10ParsePrograms where

import A02.Ex08Expressions (Cond (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A06.Ex08ParserCore (Parser (..), keyword, name, symbol, token)
import A06.Ex09ParseExpressions (condition, expression)
import Control.Applicative (many, (<|>))

-- The code and the grammar have the same shape. Each alternative says what it reads and
-- which constructor it makes.

statement :: Parser Stmt
statement = branch <|> loop <|> check <|> assignment
  where
    branch = If <$> (keyword "if" *> test) <*> block <*> (keyword "else" *> block <|> pure [])
    loop = While <$> (keyword "while" *> test) <*> block
    check = Assert <$> (keyword "assert" *> test <* symbol ";")
    assignment = (:=) <$> (name <* symbol "=") <*> (expression <* symbol ";")
    block = symbol "{" *> many statement <* symbol "}"

test :: Parser Cond
test = symbol "(" *> condition <* symbol ")"

program :: Parser Program
program = Program <$> (inputLine <|> pure []) <*> many statement
  where
    inputLine = keyword "input" *> names <* symbol ";"
    names = (:) <$> name <*> many (symbol "," *> name)

-- `token (pure ())` reads the spaces at the start, which no other token does. A program is
-- only valid if nothing is left at the end.

parseProgram :: String -> Maybe Program
parseProgram text = case runParser (token (pure ()) *> program) text of
  Just (found, "") -> Just found
  _ -> Nothing
