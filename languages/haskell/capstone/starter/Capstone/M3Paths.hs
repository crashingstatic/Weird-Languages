module Capstone.M3Paths where

import A01.Ex10Store (Store)
import A02.Ex08Expressions (Cond, Expr)
import A02.Ex09Statements (Program (..))
import A03.Ex09TreeOfChoices (Tree, bfs)
import A04.Ex06MapTheTree ()
import A04.Ex10Unknowns (unknowns)
import Capstone.M2Unknowns (World (..), explore)

-- | One way through a program, from its start to its end.
data Path = Path
  { -- | What must be true of the inputs to go this way, in order.
    conditions :: [Cond],
    -- | What each variable holds at the end, as a formula of the inputs.
    final :: Store Expr,
    -- | The assert that failed at the end, if one did.
    crashed :: Maybe Cond
  }
  deriving (Eq, Show)

-- | Every path through a program. The function says whether some conditions can all be true
-- together. A path is dropped as soon as they can't.
paths :: ([Cond] -> Bool) -> Program -> Tree Path
paths canHold program = _

-- | The paths that end in a failed assert. Those with the fewest decisions come first.
crashes :: Tree Path -> [Path]
crashes tree = _
