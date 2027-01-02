module A05.Ex02ReadTheCounterexample where

import Data.List (intercalate)
import Test.QuickCheck

-- | One line of a log file: the fields, with commas between them.
toLine :: [String] -> String
toLine = intercalate ","

-- | Split a line at its commas.
fromLine :: String -> [String]
fromLine text = case break (== ',') text of
  (field, _ : rest) -> field : fromLine rest
  (field, []) -> [field]

-- | Splitting a line gives back the fields. This isn't true for every list of fields, so
-- the law only speaks about the ones that are safe.
splitUndoesJoin :: [String] -> Property
splitUndoesJoin fields = safe fields ==> fromLine (toLine fields) == fields

-- The counterexamples were [] and [","].
--   []    becomes "", and so does [""]. Only one of them can come back.
--   [","] is one field going in and two coming out. This is how log injection works: a user
--         name with a comma in it adds a field.

safe :: [String] -> Bool
safe fields = not (null fields) && all (',' `notElem`) fields
