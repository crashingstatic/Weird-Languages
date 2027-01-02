module Capstone.M5Prune where

import A01.Ex10Store (Store)
import A02.Ex09Statements (Program (..))
import A03.Ex09TreeOfChoices (Tree)
import A03.Ex10Bisect (Interval)
import Capstone.M3Paths (Path, paths)
import Capstone.M4Solve (solve)

-- | The ranges to start from, when every input can have any value in this range.
ranges :: Interval -> Program -> Store Interval
ranges range program = _

-- | The paths that inputs from this range can really take.
livePaths :: Interval -> Program -> Tree Path
livePaths range program = _
