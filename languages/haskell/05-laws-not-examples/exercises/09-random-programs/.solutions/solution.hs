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

-- | Random expressions that use only these variables. There's always at least one.
exprs :: [Name] -> Gen Expr
exprs = nested 3

-- | The depth goes down with every operator, so an expression can't grow forever.
nested :: Int -> [Name] -> Gen Expr
nested 0 names = oneof [Lit <$> choose (-3, 12), Var <$> elements names]
nested depth names = oneof [nested 0 names, Arith <$> elements [minBound ..] <*> side <*> side]
  where
    side = nested (depth - 1) names

-- | Random conditions that use only these variables.
conds :: [Name] -> Gen Cond
conds names = Rel <$> elements [minBound ..] <*> nested 1 names <*> nested 1 names

-- | Random programs with the inputs a and b. They never read an unassigned variable.
programs :: Gen Program
programs = Program inputNames <$> oneof [block size inputNames | size <- [1 .. 5]]
  where
    inputNames = ["a", "b"]

-- | This many statements, where these variables can be read. Only an assignment adds a
-- variable for the statements after it. What a block assigns may never have happened.
block :: Int -> [Name] -> Gen [Stmt]
block 0 _ = pure []
block size names = oneof (map assignment ["a", "b", "c"] ++ map (before names) [branch, loop, counter, check])
  where
    before known statement = (:) <$> statement <*> block (size - 1) known
    assignment name = before (name : names) ((name :=) <$> exprs names)
    branch = If <$> conds names <*> inner <*> inner
    loop = While <$> conds names <*> inner
    check = Assert <$> conds names
    inner = block (size `div` 2) names
    -- A random condition almost never loops twice and then stops, so build some that do.
    counter = countTo <$> choose (2, 5) <*> exprs names
    countTo limit e = While (Rel Lt (Var "a") (Lit limit)) ["b" := e, "a" := Arith Add (Var "a") (Lit 1)]

-- | Can this program never read an unassigned variable, whichever way it goes?
wellScoped :: Program -> Bool
wellScoped (Program names statements) = case assignedAfter names statements of
  Just _ -> True
  Nothing -> False

-- | The variables that surely have a value after these statements, or Nothing if a
-- statement reads one that may not.
assignedAfter :: [Name] -> [Stmt] -> Maybe [Name]
assignedAfter names [] = Just names
assignedAfter names (statement : rest) = case statement of
  name := e | known e -> assignedAfter (name : names) rest
  Assert (Rel _ a b) | known a && known b -> assignedAfter names rest
  While (Rel _ a b) inner
    | known a && known b, Just _ <- assignedAfter names inner -> assignedAfter names rest
  If (Rel _ a b) yes no
    | known a && known b,
      Just afterYes <- assignedAfter names yes,
      Just afterNo <- assignedAfter names no ->
        assignedAfter (afterYes `intersect` afterNo) rest
  _ -> Nothing
  where
    known (Lit _) = True
    known (Var name) = name `elem` names
    known (Arith _ a b) = known a && known b
