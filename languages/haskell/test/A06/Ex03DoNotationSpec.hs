module Main (main) where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), Fault (..), RelOp (..), evalExpr)
import A05.Ex09RandomPrograms ()
import A06.Ex03DoNotation
import LawKit
import TestKit

main :: IO ()
main = exercise $ do
  it "numbers and variables" $ map (evaluate store) [Lit 7, Var "a"] `shouldBe` [Right 7, Right 5]
  it "arithmetic, with the sides in order" $ evaluate store (Arith Sub (Var "a") (Lit 3)) `shouldBe` Right 2
  it "a missing variable is a fault" $ evaluate store (Arith Add (Lit 1) (Var "z")) `shouldBe` Left (Unbound "z")
  it "the first fault is the one you get" $
    evaluate store (Arith Mul (Arith Add (Lit 1) (Var "y")) (Var "z")) `shouldBe` Left (Unbound "y")
  it "evaluate agrees with evalExpr from 02/08" $ holds (\e -> evaluate store e == evalExpr store e)
  it "decide compares the two sides in order" $
    [decide store (Rel op (Var "a") (Lit 7)) | op <- [Lt, Le, Eq, Ne]] `shouldBe` [Right True, Right True, Right False, Right True]
  it "decide passes on the first fault" $ decide store (Rel Eq (Var "y") (Var "z")) `shouldBe` Left (Unbound "y")
  it "decide passes on a fault from the right side" $ decide store (Rel Eq (Lit 1) (Var "z")) `shouldBe` Left (Unbound "z")
  where
    store = [("a", 5), ("b", 2)]
