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

instance Applicative Parser where
  pure = _
  (<*>) = ap

instance Monad Parser where
  (>>=) = _

instance Alternative Parser where
  empty = _
  (<|>) = _

-- | The words that can't be the name of a variable.
reserved :: [String]
reserved = ["input", "if", "else", "while", "assert"]

-- TASK: write these. PROBLEM.md says more.
--   satisfy   one character that passes a test
--   token     what another parser reads, and any spaces after it
--   symbol    exactly this text
--   number    a whole number
--   word      a letter, and then letters and digits
--   keyword   exactly this word
--   name      a word that isn't reserved
