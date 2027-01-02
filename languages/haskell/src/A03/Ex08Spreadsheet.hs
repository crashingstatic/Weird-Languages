module A03.Ex08Spreadsheet where

import Data.Map (Map)
import qualified Data.Map as Map

type Cell = String

-- | A formula gets a function that reads any cell, and uses it to work out a number.
type Formula = (Cell -> Int) -> Int

type Sheet = Map Cell Formula

-- TASK: write these functions. PROBLEM.md gives their types.
--   values    the number in every cell
--   whatIf    the number in one cell, if another cell held something else
