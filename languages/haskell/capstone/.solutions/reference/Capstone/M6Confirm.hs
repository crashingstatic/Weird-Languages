{-# LANGUAGE DataKinds #-}

module Capstone.M6Confirm where

import A02.Ex08Expressions (Cond)
import A02.Ex09Statements (Program (..))
import A03.Ex09TreeOfChoices (cutoff)
import A03.Ex10Bisect (Interval)
import A08.Ex08ConfirmedFindings (Finding, Status (..), confirm, suspect)
import Capstone.M3Paths (Path (..), crashes)
import Capstone.M4Solve (solve)
import Capstone.M5Prune (livePaths, ranges)
import Data.List (nubBy)
import Data.Maybe (mapMaybe)

-- | Inputs that lead down this path to its crash, and the assert that fails there. Gives
-- Nothing if the path doesn't crash, or if no inputs in the range lead down it.
predict :: Interval -> Program -> Path -> Maybe ([Int], Cond)
predict range program path = do
  failed <- crashed path
  solution <- solve (ranges range program) (conditions path)
  values <- traverse (`lookup` solution) (inputs program)
  pure (values, failed)

-- | A prediction for every crash that's at most this many decisions away. The ones with the
-- fewest decisions come first.
predictions :: Interval -> Int -> Program -> [([Int], Cond)]
predictions range depth program =
  mapMaybe (predict range program) (crashes (cutoff depth (livePaths range program)))

-- A prediction is a pair that anyone can make up. The only way from there to a confirmed
-- finding is to run the program.

-- | Run the program on the predicted inputs. If the assert really fails, this gives it, with
-- the finding.
replay :: Program -> ([Int], Cond) -> Maybe (Cond, Finding Confirmed)
replay program (values, failed) = (,) failed <$> confirm (suspect program values failed)

-- | The first finding for each assert.
firstPerAssert :: [(Cond, finding)] -> [finding]
firstPerAssert = map snd . nubBy (\(a, _) (b, _) -> a == b)

-- | One confirmed crash for each assert that inputs from this range can break, within this
-- many decisions.
findCrashes :: Interval -> Int -> Program -> [Finding Confirmed]
findCrashes range depth program = firstPerAssert (mapMaybe (replay program) (predictions range depth program))
