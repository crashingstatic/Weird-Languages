module A06.Ex08ParserCore where

import Control.Applicative (Alternative (..))
import Control.Monad (ap, guard, liftM)
import Data.Char (isAlpha, isAlphaNum, isDigit, isSpace)

-- Exercises 09 and 10 and the capstone import this module, so keep these names.

-- | Reads an `a` from the front of a text. Gives it with the text that's left, or Nothing
-- if the text doesn't start with one.
newtype Parser a = Parser {runParser :: String -> Maybe (a, String)}

instance Functor Parser where
  fmap = liftM

-- This is State and Maybe in one: the state is the text that's left, and any step can fail.

instance Applicative Parser where
  pure a = Parser (\text -> Just (a, text))
  (<*>) = ap

instance Monad Parser where
  Parser first >>= next = Parser go
    where
      go text = case first text of
        Nothing -> Nothing
        Just (a, rest) -> runParser (next a) rest

-- Both sides get the same text, so if the first one fails halfway, nothing is lost.
-- There's no "unread" to write, because nothing was ever used up.

instance Alternative Parser where
  empty = Parser (const Nothing)
  Parser first <|> Parser second = Parser go
    where
      go text = case first text of
        Nothing -> second text
        found -> found

-- | The words that can't be the name of a variable.
reserved :: [String]
reserved = ["input", "if", "else", "while", "assert"]

satisfy :: (Char -> Bool) -> Parser Char
satisfy test = Parser go
  where
    go (c : rest) | test c = Just (c, rest)
    go _ = Nothing

token :: Parser a -> Parser a
token parser = parser <* many (satisfy isSpace)

symbol :: String -> Parser String
symbol = token . traverse (\c -> satisfy (== c))

number :: Parser Int
number = token (read <$> some (satisfy isDigit))

word :: Parser String
word = token ((:) <$> satisfy isAlpha <*> many (satisfy isAlphaNum))

keyword :: String -> Parser ()
keyword wanted = do
  found <- word
  guard (found == wanted)

name :: Parser String
name = do
  found <- word
  guard (found `notElem` reserved)
  pure found
