module Capstone.M7Trust where

import A02.Ex08Expressions (Cond, Fault (..))
import A02.Ex09Statements (Program (..))
import A03.Ex10Bisect (Interval (..))
import Slowly (slowly)
import Test.QuickCheck

-- | Something that predicts the crashes of a program: inputs, and the assert they break.
type Tool = Program -> [([Int], Cond)]

-- | The inputs and the number of decisions that the tools in this milestone look at.
smallRange :: Interval
smallRange = Interval 0 15

smallDepth :: Int
smallDepth = 7

-- | The assert that a program really breaks on these inputs, within `smallDepth` decisions.
-- This is complete. It uses an interpreter that shares no code with yours, and that gives up
-- on a run that takes too long.
realCrash :: Program -> [Int] -> Maybe Cond
realCrash program values = case slowly smallDepth (body program) (zip (inputs program) values) of
  Just (_, Left (AssertFailed c)) -> Just c
  _ -> Nothing

-- | Every crash that the tool predicts for this program is real.
everyCrashIsReal :: Tool -> Program -> Property
everyCrashIsReal tool program = _

-- | The tool predicts every assert that some inputs from `smallRange` really break.
noCrashIsMissed :: Tool -> Program -> Property
noCrashIsMissed tool program = _
