module A05.Ex09RandomPrograms where

import A01.Ex10Store (Name)
import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A05.Ex07ShrinkWell (shrinkExpr)
import Data.List (intersect)
import Test.QuickCheck

-- Later aspects and the capstone use these two instances, so keep them as they are.

instance Arbitrary Expr where
  arbitrary = exprs ["a", "b"]
  shrink = shrinkExpr

-- | Shrinking leaves out statements and makes expressions simpler. It uses your
-- `wellScoped` to drop the results that need a variable that's gone.
instance Arbitrary Program where
  arbitrary = programs
  shrink (Program names statements) =
    [p | p <- map (Program names) (shrinkBlock statements), wellScoped p]
    where
      shrinkBlock = shrinkList simpler
      simpler statement = case statement of
        name := e -> map (name :=) (shrinkExpr e)
        Assert c -> map Assert (shrinkCond c)
        If c yes no ->
          (yes ++ no)
            ++ [If c yes' no | yes' <- shrinkBlock yes]
            ++ [If c yes no' | no' <- shrinkBlock no]
            ++ [If c' yes no | c' <- shrinkCond c]
        While c inner -> inner ++ [While c inner' | inner' <- shrinkBlock inner]
      shrinkCond (Rel op a b) = [Rel op a' b | a' <- shrinkExpr a] ++ [Rel op a b' | b' <- shrinkExpr b]

-- TASK: replace the blanks. You'll want more functions of your own.

-- | Random expressions that use only these variables. There's always at least one.
exprs :: [Name] -> Gen Expr
exprs names = _

-- | Random conditions that use only these variables.
conds :: [Name] -> Gen Cond
conds names = _

-- | Random programs with the inputs a and b. They never read an unassigned variable.
programs :: Gen Program
programs = _

-- | Can this program never read an unassigned variable, whichever way it goes?
wellScoped :: Program -> Bool
wellScoped (Program names statements) = _
