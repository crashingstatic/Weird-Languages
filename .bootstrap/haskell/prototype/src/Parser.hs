-- | Aspect 06, exercises 08-10. Parser combinators, then a parser for the language.
module Parser where

import Control.Applicative
import Control.Monad
import Data.Char
import Store
import Syntax

newtype Parser a = Parser { runParser :: String -> Maybe (a, String) }
instance Functor Parser where fmap = liftM
instance Applicative Parser where pure a = Parser (\s -> Just (a, s)); (<*>) = ap
instance Monad Parser where Parser p >>= k = Parser (\s -> p s >>= \(a, s') -> runParser (k a) s')
instance Alternative Parser where
  empty = Parser (const Nothing)
  Parser p <|> Parser q = Parser (\s -> p s <|> q s)

satisfy :: (Char -> Bool) -> Parser Char
satisfy f = Parser (\s -> case s of (c : cs) | f c -> Just (c, cs); _ -> Nothing)

token :: Parser a -> Parser a
token p = p <* many (satisfy isSpace)
symbol, keyword :: String -> Parser ()
symbol = token . mapM_ (satisfy . (==))
keyword w = token (many (satisfy isAlpha) >>= guard . (== w))
name :: Parser Name
name = token $ do
  n <- (:) <$> satisfy isAlpha <*> many (satisfy isAlphaNum)
  n <$ guard (n `notElem` ["if", "else", "while", "assert", "input"])
number :: Parser Int
number = token (read <$> some (satisfy isDigit))

chainl1 :: Parser a -> Parser (a -> a -> a) -> Parser a
chainl1 p op = p >>= rest where rest a = (do f <- op; b <- p; rest (f a b)) <|> pure a

expr, term, atom :: Parser Expr
expr = chainl1 term (Arith Add <$ symbol "+" <|> Arith Sub <$ symbol "-")
term = chainl1 atom (Arith Mul <$ symbol "*")
atom = Lit <$> number <|> Var <$> name <|> symbol "(" *> (negative <|> expr) <* symbol ")"
  where negative = Lit . negate <$> (symbol "-" *> number)

cond :: Parser Cond
cond = do
  a <- expr
  op <- Le <$ symbol "<=" <|> Lt <$ symbol "<" <|> Eq <$ symbol "==" <|> Ne <$ symbol "!="
  Rel op a <$> expr

stmt :: Parser Stmt
stmt = ifS <|> while <|> assert <|> assign where
  ifS = If <$> (keyword "if" *> parens cond) <*> block <*> (keyword "else" *> block <|> pure [])
  while = While <$> (keyword "while" *> parens cond) <*> block
  assert = Assert <$> (keyword "assert" *> parens cond <* symbol ";")
  assign = (:=) <$> (name <* symbol "=") <*> (expr <* symbol ";")
  parens p = symbol "(" *> p <* symbol ")"
  block = symbol "{" *> many stmt <* symbol "}"

program :: Parser Program
program = Program <$> (keyword "input" *> names <* symbol ";") <*> many stmt
  where names = (:) <$> name <*> many (symbol "," *> name)

parseProgram :: String -> Maybe Program
parseProgram s = case runParser program (dropWhile isSpace s) of Just (p, "") -> Just p; _ -> Nothing
