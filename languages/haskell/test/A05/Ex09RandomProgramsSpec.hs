module Main (main) where

import A01.Ex10Store (Store, writeVar)
import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), Fault (..), RelOp (..), evalCond, evalExpr)
import A02.Ex09Statements (Program (..), Stmt (..))
import A05.Ex09RandomPrograms
import Data.List (intersect, isInfixOf)
import LawKit
import Test.QuickCheck (shrink)
import TestKit

main :: IO ()
main = exercise $ do
  it "exprs uses only the variables it's given" $
    take 1 [e | e <- samples 300 (exprs ["p", "q"]), not (all (`elem` ["p", "q"]) (namesIn e))] `shouldBe` []
  it "exprs makes numbers, variables and every operator" $
    [word | word <- ["Lit", "Var", "Arith Add", "Arith Sub", "Arith Mul"], not (any ((word `isInfixOf`) . show) someExprs)] `shouldBe` []
  it "exprs makes small expressions as well as larger ones" $ do
    atLeast 10 [size e == 1 | e <- someExprs]
    atLeast 10 [size e >= 5 | e <- someExprs]
  it "conds uses every comparison, and can go either way" $ do
    [op | op <- [minBound ..], op `notElem` [op' | Rel op' _ _ <- someConds]] `shouldBe` []
    atLeast 15 [evalCond start c == Right True | c <- someConds]
    atLeast 15 [evalCond start c == Right False | c <- someConds]
  it "conds sometimes compares two different expressions that are equal" $
    atLeast 1 [x /= y && evalExpr start x == evalExpr start y | Rel _ x y <- samples 1000 (conds ["a", "b"])]
  it "wellScoped accepts programs that only read what's been assigned" $
    filter (not . wellScoped . fromA) [[], ["c" := a, "a" := c], [Assert (a `is` a)], [If (a `is` a) ["c" := a] ["c" := a], "a" := c], [While (a `is` a) ["c" := a, "a" := c]]]
      `shouldBe` []
  it "wellScoped rejects reading a variable before it's assigned" $
    filter (wellScoped . fromA) [["a" := c], ["c" := plus c a], [Assert (a `is` c)], ["b" := a, If (c `is` a) [] []], [While (a `is` c) []], [While (a `is` a) ["a" := c, "c" := a]]]
      `shouldBe` []
  it "wellScoped knows that a block may not have run" $
    filter (wellScoped . fromA) [[If (a `is` a) ["c" := a] [], "a" := c], [If (a `is` a) [] ["c" := a], "a" := c], [While (a `is` a) ["c" := a], "a" := c]]
      `shouldBe` []
  it "every program has the inputs a and b" $ take 1 [inputs p | p <- some, inputs p /= ["a", "b"]] `shouldBe` []
  it "no program can read an unassigned variable" $ take 1 [p | p <- some, scope (inputs p) (body p) == Nothing] `shouldBe` []
  it "some programs assign a third variable" $ atLeast 10 [any (`notElem` ["a", "b"]) (assigned (body p)) | p <- some]
  it "there are short programs and long ones, but none is huge" $ do
    atLeast 5 [length (body p) == 1 | p <- some]
    atLeast 15 [length (body p) >= 4 | p <- some]
    maximum [count (body p) | p <- some] < 100 `shouldBe` True
  it "every kind of statement is common, even inside another" $ do
    atLeast 15 [any isAssert (everything (body p)) | p <- some]
    atLeast 15 [any isIf (everything (body p)) | p <- some]
    atLeast 15 [any isWhile (everything (body p)) | p <- some]
    atLeast 5 [any nested (everything (body p)) | p <- some]
  it "some loops go around twice or more and then stop" $
    atLeast 5 [or [loops >= 2 | Just (loops, _) <- outcomes p] | p <- some]
  it "some asserts fail and some don't" $ do
    atLeast 10 [or [True | Just (_, Left (AssertFailed _)) <- outcomes p] | p <- some]
    atLeast 5 [any isAssert (body p) && or [True | Just (_, Right _) <- outcomes p] | p <- some]
  it "a shrunk program still never reads an unassigned variable" $
    take 1 [p' | p <- take 60 some, p' <- take 40 (shrink p), scope (inputs p') (body p') == Nothing] `shouldBe` []
  where
    a = Var "a"
    c = Var "c"
    is = Rel Eq
    plus = Arith Add
    fromA = Program ["a"]
    start = [("a", 2), ("b", 5)]
    someExprs = samples 300 (exprs ["a", "b"])
    someConds = samples 300 (conds ["a", "b"])
    some = samples 400 programs

    atLeast :: Int -> [Bool] -> Expectation
    atLeast percent answers
      | found >= percent = pure ()
      | otherwise = expectationFailure ("only " ++ show found ++ "% do, and it should be " ++ show percent ++ "% or more")
      where
        found = length (filter id answers) * 100 `div` length answers

    size :: Expr -> Int
    size (Arith _ x y) = 1 + size x + size y
    size _ = 1
    namesIn (Var name) = [name]
    namesIn (Arith _ x y) = namesIn x ++ namesIn y
    namesIn _ = []

    blocks (If _ yes no) = [yes, no]
    blocks (While _ inner) = [inner]
    blocks _ = []
    everything statements = statements ++ concatMap (concatMap everything . blocks) statements
    count = length . everything
    assigned statements = [name | name := _ <- everything statements]
    isAssert s = case s of Assert _ -> True; _ -> False
    isIf s = case s of If {} -> True; _ -> False
    isWhile s = case s of While {} -> True; _ -> False
    nested s = any (not . null . blocks) (concat (blocks s))

    -- The variables that surely have a value afterwards.
    scope names [] = Just names
    scope names (s : rest) = case s of
      name := e | ok names e -> scope (name : names) rest
      Assert (Rel _ x y) | ok names x, ok names y -> scope names rest
      While (Rel _ x y) inner | ok names x, ok names y, Just _ <- scope names inner -> scope names rest
      If (Rel _ x y) yes no
        | ok names x, ok names y, Just l <- scope names yes, Just r <- scope names no -> scope (l `intersect` r) rest
      _ -> Nothing
    ok names e = all (`elem` names) (namesIn e)

    -- Run a program on a few inputs, for at most 60 decisions. Gives the most times that
    -- a loop went around, and how the program ended.
    outcomes p = [steps 60 0 (map ((,) 0) (body p)) [("a", x), ("b", y)] | x <- [0, 1, 3], y <- [0, 2, 7]]
    steps :: Int -> Int -> [(Int, Stmt)] -> Store Int -> Maybe (Int, Either Fault (Store Int))
    steps _ most [] store = Just (most, Right store)
    steps fuel most ((around, s) : rest) store = case s of
      name := e -> either (stop most) (\v -> steps fuel most rest (writeVar name v store)) (evalExpr store e)
      Assert k -> decide k (steps (fuel - 1) most rest store) (stop most (AssertFailed k))
      If k yes no -> decide k (steps (fuel - 1) most (map ((,) 0) yes ++ rest) store) (steps (fuel - 1) most (map ((,) 0) no ++ rest) store)
      While k inner ->
        decide
          k
          (steps (fuel - 1) (max most (around + 1)) (map ((,) 0) inner ++ (around + 1, s) : rest) store)
          (steps (fuel - 1) most rest store)
      where
        decide k yes no
          | fuel <= 0 = Nothing
          | otherwise = either (stop most) (\b -> if b then yes else no) (evalCond store k)
    stop most fault = Just (most, Left fault)
