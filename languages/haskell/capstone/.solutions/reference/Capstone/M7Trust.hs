module Capstone.M7Trust where

import A02.Ex08Expressions (Cond, Fault (..))
import A02.Ex09Statements (Program (..))
import A03.Ex10Bisect (Interval (..))
import Data.List (nub)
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
realCrash :: Program -> [Int] -> Maybe Cond
realCrash program values = case slowly smallDepth (body program) (zip (inputs program) values) of
  Just (_, Left (AssertFailed c)) -> Just c
  _ -> Nothing

-- | The tool never cries wolf.
everyCrashIsReal :: Tool -> Program -> Property
everyCrashIsReal tool program =
  conjoin [realCrash program values === Just failed | (values, failed) <- tool program]

-- With two inputs from 0 to 15 there are 256 cases, so "none" can be checked instead of
-- believed. Bugs that need large inputs usually have a small relative.

-- | The tool finds every assert that any inputs can break.
noCrashIsMissed :: Tool -> Program -> Property
noCrashIsMissed tool program =
  classify (not (null real)) "really crashes" (filter (`notElem` predicted) real === [])
  where
    predicted = map snd (tool program)
    real = nub [failed | values <- everyInput, Just failed <- [realCrash program values]]
    everyInput = traverse (const [lo smallRange .. hi smallRange]) (inputs program)
