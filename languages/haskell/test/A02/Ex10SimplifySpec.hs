{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A02.Ex08Expressions (ArithOp (..), Expr (..), evalExpr)
import A02.Ex10Simplify
import TestKit

main :: IO ()
main = exercise $ do
  it "leaves numbers and variables alone" $ map simplify [Lit 0, Var "x"] `shouldBe` [Lit 0, Var "x"]
  it "works out arithmetic on numbers" $
    [simplify (Arith op (Lit 7) (Lit 3)) | op <- [Add, Sub, Mul]] `shouldBe` [Lit 10, Lit 4, Lit 21]
  it "x + 0, 0 + x and x - 0 are x" $
    map simplify [Arith Add x (Lit 0), Arith Add (Lit 0) x, Arith Sub x (Lit 0)] `shouldBe` [x, x, x]
  it "x * 1 and 1 * x are x" $
    map simplify [Arith Mul x (Lit 1), Arith Mul (Lit 1) x] `shouldBe` [x, x]
  it "x * 0 and 0 * x are 0" $
    map simplify [Arith Mul x (Lit 0), Arith Mul (Lit 0) x] `shouldBe` [Lit 0, Lit 0]
  it "simplifies inside an expression" $
    simplify (Arith Add (Arith Mul (Lit 1) x) (Arith Add (Var "y") (Lit 0))) `shouldBe` Arith Add x (Var "y")
  it "one result can make another rule fit: (3 - 2) * x + (x * 0) is x" $
    simplify (Arith Add (Arith Mul (Arith Sub (Lit 3) (Lit 2)) x) (Arith Mul x (Lit 0))) `shouldBe` x
  it "never changes the meaning (8,112 expressions, 3 values of x)" $
    take 1 [(e, simplify e) | e <- expressions, n <- [-1, 2, 5], value n (simplify e) /= value n e] `shouldBe` []
  it "never makes an expression larger" $
    take 1 [(e, simplify e) | e <- expressions, size (simplify e) > size e] `shouldBe` []
  where
    x = Var "x"
    value n = evalExpr [("x", n)]
    size e = case e of
      Arith _ a b -> 1 + size a + size b
      _ -> 1 :: Int
    combineAll es = [Arith op a b | op <- [Add, Sub, Mul], a <- es, b <- es]
    atoms = [Lit 0, Lit 1, Lit 2, x]
    expressions = combineAll (atoms ++ combineAll atoms)
