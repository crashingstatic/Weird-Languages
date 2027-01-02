module A03.Ex08Spreadsheet where

import Data.Map (Map)
import qualified Data.Map as Map

type Cell = String

-- | A formula gets a function that reads any cell, and uses it to work out a number.
type Formula = (Cell -> Int) -> Int

type Sheet = Map Cell Formula

-- `results` is given to the formulas that make it. Each number is computed when a formula
-- first asks for it, so the dependencies sort themselves out.

values :: Sheet -> Map Cell Int
values sheet = results
  where
    results = Map.map (\formula -> formula (readCell results)) sheet

whatIf :: Cell -> Int -> Sheet -> Cell -> Int
whatIf changed number sheet = readCell (values (Map.insert changed (const number) sheet))

readCell :: Map Cell Int -> Cell -> Int
readCell results cell = Map.findWithDefault 0 cell results
