{-# LANGUAGE DataKinds #-}
{-# LANGUAGE RoleAnnotations #-}

module A08.Ex08ConfirmedFindings
  ( Status (..),
    Finding,
    suspect,
    confirm,
    report,
  )
where

import A02.Ex08Expressions (Cond, Fault (..))
import A02.Ex09Statements (Program (..))
import A04.Ex08Render (Render (..))
import A07.Ex08OrdinaryMachine (runOrdinary)
import Data.List (intercalate)

data Status = Candidate | Confirmed

-- Without this line, `coerce` turns a candidate into a confirmed finding, because the two
-- look the same in memory.

type role Finding nominal

-- It would be safe to export the names of the fields only if nobody could write to them.
-- Whoever has the name of a field can also write `finding {values = [0]}`, and gets a
-- confirmed finding with other evidence.

-- | A program, values for its inputs, and the assert that they're said to break.
data Finding (status :: Status) = Finding Program [Int] Cond

suspect :: Program -> [Int] -> Cond -> Finding Candidate
suspect = Finding

-- This is the only place where a confirmed finding is made, so it's the only code you have
-- to read to trust every report.

confirm :: Finding Candidate -> Maybe (Finding Confirmed)
confirm (Finding program values broken) =
  case runOrdinary (body program) (zip (inputs program) values) of
    Left (AssertFailed c) | c == broken -> Just (Finding program values broken)
    _ -> Nothing

report :: Finding Confirmed -> String
report (Finding program values broken) =
  "Crash confirmed: " ++ intercalate ", " (zipWith input (inputs program) values) ++ "\n  assert(" ++ render broken ++ ") failed"
  where
    input name value = name ++ " = " ++ show value
