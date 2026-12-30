{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A01.Ex10Store (writeVar)
import A02.Ex08Expressions
import TestKit

main :: IO ()
main = exercise $ do
  it "arith" $ [arith op 7 3 | op <- [Add, Sub, Mul]] `shouldBe` [10, 4, 21]
  it "rel with a smaller, an equal and a larger number" $
    [[rel op a 5 | a <- [4, 5, 6]] | op <- [Lt, Le, Eq, Ne]]
      `shouldBe` [[True, False, False], [True, True, False], [False, True, False], [True, False, True]]
  it "evalExpr of a number" $ evalExpr [] (Lit 7) `shouldBe` Right 7
  it "evalExpr of a variable" $ evalExpr store (Var "x") `shouldBe` Right 10
  it "evalExpr of 2 * (x - y)" $
    evalExpr store (Arith Mul (Lit 2) (Arith Sub (Var "x") (Var "y"))) `shouldBe` Right 14
  it "evalExpr names a variable that has no value" $
    evalExpr store (Arith Add (Var "x") (Var "z")) `shouldBe` Left (Unbound "z")
  it "evalExpr names the leftmost one if several have no value" $
    evalExpr store (Arith Add (Arith Mul (Var "p") (Var "q")) (Var "r")) `shouldBe` Left (Unbound "p")
  it "evalCond of y < x" $ evalCond store (Rel Lt (Var "y") (Var "x")) `shouldBe` Right True
  it "evalCond of x == 11" $ evalCond store (Rel Eq (Var "x") (Lit 11)) `shouldBe` Right False
  it "evalCond passes on a fault" $
    evalCond store (Rel Ne (Lit 1) (Var "z")) `shouldBe` Left (Unbound "z")
  it "opposite is True exactly when the condition is False" $
    [ (op, a, b)
    | op <- [Lt, Le, Eq, Ne],
      a <- [1 .. 3],
      b <- [1 .. 3],
      let condition = Rel op (Lit a) (Lit b),
      evalCond [] (opposite condition) /= fmap not (evalCond [] condition)
    ]
      `shouldBe` []
  where
    store = writeVar "x" 10 (writeVar "y" 3 [])
