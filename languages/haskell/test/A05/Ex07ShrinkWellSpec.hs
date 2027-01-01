module Main (main) where

import A02.Ex08Expressions (ArithOp (..), Expr (..), evalExpr)
import A05.Ex07ShrinkWell
import TestKit

main :: IO ()
main = exercise $ do
  it "a number shrinks to simpler numbers" $ shrinkExpr (Lit 4) `shouldBe` [Lit 0, Lit 2, Lit 3]
  it "0 and variables can't get any simpler" $ map shrinkExpr [Lit 0, x] `shouldBe` [[], []]
  it "an operator shrinks to each of its sides" $
    [e `elem` shrinkExpr (Arith Mul x (Lit 0)) | e <- [x, Lit 0]] `shouldBe` [True, True]
  it "nothing shrinks to itself" $ [e | e <- some, e `elem` shrinkExpr e] `shouldBe` []
  it "a bug with 0 - y shrinks to its smallest case" $
    smallest zeroMinus big `isOneOf` [Arith Sub (Lit 0) (Lit 1), Arith Sub (Lit 0) x]
  it "so does a bug with x * 0" $
    smallest timesZero big `isOneOf` [Arith Mul (Lit 1) (Lit 0), Arith Mul x (Lit 0)]
  it "so does a bug with numbers above 9" $ smallest (hasNumber (> 9)) big `shouldBe` Lit 10
  it "a bug that needs a variable keeps the variable" $ smallest squaresX big `shouldBe` Arith Mul x x
  it "big steps come first, so shrinking a deep expression takes few tries" $
    (tries (hasNumber (> 99)) (Arith Mul (Arith Add deep (Lit 100)) deep) < 100) `shouldBe` True
  where
    x = Var "x"
    store = [("x", 7)]

    -- Which one you get depends on the side that you try first.
    found `isOneOf` small
      | found `elem` small = pure ()
      | otherwise = expectationFailure ("this can be made smaller, or it doesn't show the bug: " ++ show found)

    -- Always move on to the first simpler version that still fails, like QuickCheck.
    smallest fails e = case filter fails (shrinkExpr e) of
      simpler : _ -> smallest fails simpler
      [] -> e
    tries :: (Expr -> Bool) -> Expr -> Int
    tries fails e = case break fails (shrinkExpr e) of
      (passed, simpler : _) -> length passed + 1 + tries fails simpler
      (passed, []) -> length passed

    -- Does this wrong rewrite rule change the value of the expression?
    changes rule e = evalExpr store (everywhere rule e) /= evalExpr store e
    everywhere rule (Arith op a b) = rule (Arith op (everywhere rule a) (everywhere rule b))
    everywhere _ e = e
    zeroMinus = changes (\e -> case e of Arith Sub (Lit 0) b -> b; _ -> e)
    timesZero = changes (\e -> case e of Arith Mul a (Lit 0) -> a; _ -> e)
    hasNumber test (Lit n) = test n
    hasNumber test (Arith _ a b) = hasNumber test a || hasNumber test b
    hasNumber _ _ = False
    squaresX (Arith op a b) = (op == Mul && a == x && b == x) || squaresX a || squaresX b
    squaresX _ = False

    big =
      Arith
        Add
        (Arith Mul (Arith Add x (Lit 12)) (Arith Sub (Lit 0) (Arith Add (Lit 5) x)))
        (Arith Sub (Arith Add (Arith Mul x x) (Lit 3)) (Arith Mul (Arith Add (Lit 6) x) (Lit 0)))
    deep = foldr (\n e -> if even n then Arith Add e (Arith Mul x (Lit n)) else Arith Sub (Lit n) e) (Arith Sub (Lit 0) (Lit 9)) [1 .. 60]
    some = [Lit 5, Lit (-3), x, Arith Add x x, Arith Mul (Lit 0) (Lit 0), big]
