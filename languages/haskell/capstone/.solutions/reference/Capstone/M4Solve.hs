module Capstone.M4Solve where

import A01.Ex09MaybeInsteadOfNull (safeHead)
import A01.Ex10Store (Name, Store, writeVar)
import A02.Ex08Expressions (Cond (..), Expr (..), RelOp (..))
import A03.Ex09TreeOfChoices (Step (..), dfs, unfoldTree)
import A03.Ex10Bisect (Interval (..), Verdict (..), halves)
import A04.Ex09NumbersOrRanges (evalIn)
import Data.List (sortOn)

-- `evalIn` runs a formula on whole ranges, so one look at a condition can rule out millions
-- of inputs. Nobody wrote anything new for that. It's the Interval instance from aspect 04.

-- | What a condition is for every choice of values from these ranges.
judge :: Store Interval -> Cond -> Verdict
judge box (Rel op a b) = case (evalIn box a, evalIn box b) of
  (Right x, Right y) -> compareRanges op x y
  _ -> Unsure

compareRanges :: RelOp -> Interval -> Interval -> Verdict
compareRanges op x y = case op of
  Lt
    | hi x < lo y -> Always
    | lo x >= hi y -> Never
  Le
    | hi x <= lo y -> Always
    | lo x > hi y -> Never
  Eq
    | lo x == hi x && x == y -> Always
    | hi x < lo y || hi y < lo x -> Never
  Ne -> case compareRanges Eq x y of
    Always -> Never
    Never -> Always
    Unsure -> Unsure
  _ -> Unsure

-- | Values from these ranges that make all the conditions true, if there are any.
solve :: Store Interval -> [Cond] -> Maybe (Store Int)
solve start = safeHead . dfs . unfoldTree step . (,) start
  where
    step (box, conds)
      | any (\(_, range) -> lo range > hi range) box = NoAnswer
      | any ((== Never) . snd) verdicts = NoAnswer
      | null unsure = Answer (map (fmap lo) box)
      | otherwise = case widest box unsure of
          Nothing -> NoAnswer
          Just (name, range) ->
            let (left, right) = halves range
             in Split (writeVar name left box, unsure) (writeVar name right box, unsure)
      where
        verdicts = [(c, judge box c) | c <- conds]
        -- What's always true here is also true in every smaller box.
        unsure = [c | (c, Unsure) <- verdicts]

-- Splitting an input that no open condition mentions would only double the work.

-- | The widest range among the variables of these conditions, if any can still be split.
widest :: Store Interval -> [Cond] -> Maybe (Name, Interval)
widest box conds = safeHead (sortOn (\(_, range) -> lo range - hi range) splittable)
  where
    splittable = [(name, range) | (name, range) <- box, lo range < hi range, name `elem` names]
    names = concat [variables a ++ variables b | Rel _ a b <- conds]

variables :: Expr -> [Name]
variables (Lit _) = []
variables (Var name) = [name]
variables (Arith _ a b) = variables a ++ variables b
