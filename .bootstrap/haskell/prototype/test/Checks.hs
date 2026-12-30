-- | Evidence that the shared modules fit together and the capstone works.
module Main where

import Control.Exception (evaluate)
import Control.Monad.State
import Data.Maybe
import System.Exit
import System.Timeout
import Test.QuickCheck

import Domain
import Machine
import Parser
import Store
import Symbolic
import Syntax
import Tree

-- Aspect 05, exercise 09: well-scoped random programs over inputs a and b.
genExpr :: Int -> Gen Expr
genExpr 0 = oneof [Lit <$> choose (-3, 12), Var <$> elements ["a", "b"]]
genExpr n = oneof [genExpr 0, Arith <$> elements [minBound ..] <*> genExpr (n - 1) <*> genExpr (n - 1)]

genCond :: Gen Cond
genCond = Rel <$> elements [minBound ..] <*> genExpr 1 <*> genExpr 1

genStmts :: Int -> Gen [Stmt]
genStmts 0 = pure []
genStmts n = (:) <$> oneof [assign, branching, loop, counting, Assert <$> genCond] <*> genStmts (n - 1)
  where
    assign = (:=) <$> elements ["a", "b"] <*> genExpr 2
    branching = If <$> genCond <*> genStmts (n `div` 2) <*> genStmts (n `div` 2)
    loop = While <$> genCond <*> genStmts (n `div` 2)
    -- A random condition almost never loops twice and then stops, so build some that do.
    counting = do
      limit <- choose (2, 4)
      step <- genExpr 1
      pure (While (Rel Lt (Var "a") (Lit limit)) ["b" := step, "a" := Arith Add (Var "a") (Lit 1)])

instance Arbitrary Expr where arbitrary = sized (genExpr . min 4)
instance Arbitrary Cond where arbitrary = genCond
instance Arbitrary Program where
  arbitrary = Program ["a", "b"] <$> (choose (1, 5) >>= genStmts)
  shrink (Program i b) = Program i <$> shrinkList inner b
    where inner (If _ t e) = t ++ e
          inner (While _ w) = w
          inner _ = []

env :: v -> v -> Name -> Maybe v
env a b n = lookup n [("a", a), ("b", b)]

-- | The oracle: an independent interpreter that gives up after `fuel` branches.
runFuel :: Int -> [Stmt] -> Store Int -> Maybe (Either Fault (Store Int))
runFuel _ [] s = Just (Right s)
runFuel fuel (st : rest) s = case st of
  x := e -> either (Just . Left) (\v -> runFuel fuel rest (writeVar x v s)) (evalExpr s e)
  If c t e -> spend c (\b -> (if b then t else e) ++ rest)
  While c b -> spend c (\go -> if go then b ++ st : rest else rest)
  Assert c -> if test c then spend c (const rest) else if fuel > 0 then Just (Left (AssertFailed c)) else Nothing
  where test (Rel op a b) = either (const False) id (rel op <$> evalExpr s a <*> evalExpr s b)
        spend c next = if fuel > 0 then runFuel (fuel - 1) (next (test c)) s else Nothing

bytes, small :: Interval
bytes = Interval 0 255
small = Interval 0 15

main :: IO ()
main = do
  let load = fromJust . parseProgram
      overflow = load "input len, off; if (len < 64) { if (off < 64) { end = off + len; assert(end <= 64); } }"
      loop = load "input n, key; i = 0; while (i < n) { i = i + 1; } if (key * key == 7 * n + 4) { assert(i != 11); }"
      endless = load "input n; i = 0; while (0 < n) { i = i + 1; } assert(n != 0);"
      first p = listToMaybe (findCrashes bytes maxBound p)
      hit order = timeout 2000000 (evaluate (length (take 1 (filter (isJust . crashed) (order (paths bytes endless))))))
  let unchecked = input <$> first overflow
      behindLoop = input <$> first loop
  putStrLn ("missing bounds check: " ++ show unchecked)
  putStrLn ("behind a loop:        " ++ show behindLoop)
  b <- hit bfs
  d <- hit dfs
  putStrLn ("crash beside an endless loop: bfs " ++ maybe "never returns" (const "finds it") b
            ++ ", dfs " ++ maybe "never returns" (const "finds it") d)
  results <- sequence
    [ check "parse undoes render" 300 (\p -> parseProgram (render p) === Just p)
    , check "simplify keeps the meaning" 1000 (\e x y -> evalIn (env x y) (simplify e) === (evalIn (env x y) e :: Maybe Int))
    , check "opposite is the negation" 1000 (\c x y -> truth x y (opposite c) === not (truth x y c))
    , check "intervals contain the real result" 1000 (\e x y (NonNegative w) ->
        let v = fromJust (evalIn (env x y) e) :: Int
            i = fromJust (evalIn (env (Interval (x - w) x) (Interval y (y + w))) e)
        in lo i <= v && v <= hi i)
    , check "the general machine agrees with the direct one" 300 (\p -> forAll (choose (0, 20)) (\x ->
        let s = [("a", x), ("b", 3)]
            general = execStateT (exec (body p) :: Concrete ()) s
        in case runFuel 200 (body p) s of
             Nothing -> property Discard
             Just r -> (general, run (body p) s) === (r, r)))
    , check "every crash found is real" 300 (\p ->
        all (isJust . confirm p) (candidates small 8 p))
    , check "no crash is missed (all 256 inputs tried)" 300 (\p ->
        let real = or [True | x <- [0 .. 15], y <- [0 .. 15], Just (Left _) <- [runFuel 7 (body p) [("a", x), ("b", y)]]]
        in classify real "really crashes" (real ==> not (null (findCrashes small 7 p))))
    ]
  if all isSuccess results && isJust unchecked && isJust behindLoop && isJust b && isNothing d then putStrLn "All checks passed." else exitFailure
  where
    check title n p = putStr (title ++ ": ") >> quickCheckWithResult stdArgs { maxSuccess = n, maxDiscardRatio = 20 } p
    truth :: Int -> Int -> Cond -> Bool
    truth x y (Rel op l r) = fromJust (rel op <$> evalIn (env x y) l <*> evalIn (env x y) r)
