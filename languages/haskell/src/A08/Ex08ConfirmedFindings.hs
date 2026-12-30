{-# LANGUAGE DataKinds #-}
{-# LANGUAGE RoleAnnotations #-}

module A08.Ex08ConfirmedFindings
  ( Status (..),
    Finding,
    -- TASK: list your functions here. What isn't in this list can't be used outside.
  )
where

import A02.Ex08Expressions (Cond, Fault (..))
import A02.Ex09Statements (Program (..))
import A04.Ex08Render (Render (..))
import A07.Ex08OrdinaryMachine (runOrdinary)
import Data.List (intercalate)

data Status = Candidate | Confirmed

-- | A program, values for its inputs, and the assert that they're said to break.
data Finding (status :: Status) = Finding Program [Int] Cond

-- TASK: write these, and make sure that nobody can forge a confirmed finding.
--   suspect   a finding that nobody has checked yet
--   confirm   run the program, and see
--   report    the text for the bug report
