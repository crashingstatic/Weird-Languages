module Capstone.M5Prune where

import A01.Ex10Store (Store)
import A02.Ex09Statements (Program (..))
import A03.Ex09TreeOfChoices (Tree)
import A03.Ex10Bisect (Interval)
import Capstone.M3Paths (Path, paths)
import Capstone.M4Solve (solve)
import Data.Maybe (isJust)

-- | The ranges to start from, when every input can have any value in this range.
ranges :: Interval -> Program -> Store Interval
ranges range program = [(name, range) | name <- inputs program]

-- The explorer doesn't know that there's a solver, and the solver doesn't know that there
-- are paths. A function is all they need to work together.

-- | The paths that inputs from this range can really take.
livePaths :: Interval -> Program -> Tree Path
livePaths range program = paths (isJust . solve (ranges range program)) program
