-- | For the capstone's tests about random programs. You don't need to read it.
module Tame (isTame) where

import A01.Ex10Store (Name)
import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import Data.List (union)
import Data.Maybe (fromMaybe)

-- | With inputs from 0 to 15 and at most 7 rounds of any loop, do all numbers stay far away
-- from the largest Int, and all formulas short? If a number wraps around, ranges are wrong.
-- And if a formula doubles in every round, no tool that writes it out is fast.
isTame :: Program -> Bool
isTame program = largest 15 number numbers (2 ^ (60 :: Int)) && largest 1 (const 1) (\_ x y -> x + y) 500
  where
    number = abs . toInteger
    numbers op x y = maximum [x, y, if op == Mul then x * y else x + y]

    -- Is the largest size of anything below this limit?
    largest input literal combined limit = snd (block (body program) ([(name, input) | name <- inputs program], 0)) < limit
      where
        -- The size of each variable, and the largest size so far.
        block :: [Stmt] -> ([(Name, Integer)], Integer) -> ([(Name, Integer)], Integer)
        block statements state = foldl step state statements
        step (sizes, top) statement = case statement of
          name := e -> let n = size sizes e in ((name, n) : filter ((/= name) . fst) sizes, max top n)
          Assert c -> (sizes, max top (condition sizes c))
          If c yes no -> let start = (sizes, max top (condition sizes c)) in larger (block yes start) (block no start)
          While c inner ->
            let again state@(known, most) = larger state (block inner (known, max most (condition known c)))
                (after, most') = iterate again (sizes, top) !! 7
             in (after, max most' (condition after c))
        larger (a, top) (b, top') = ([(name, max (value a name) (value b name)) | name <- map fst a `union` map fst b], max top top')
        value sizes name = fromMaybe 0 (lookup name sizes)
        condition sizes (Rel _ a b) = max (size sizes a) (size sizes b)
        size _ (Lit n) = literal n
        size sizes (Var name) = value sizes name
        size sizes (Arith op a b) = min limit (combined op (size sizes a) (size sizes b))
