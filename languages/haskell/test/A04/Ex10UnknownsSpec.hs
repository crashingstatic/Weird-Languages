{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A01.Ex10Store (Name, Store, readVar)
import A02.Ex08Expressions (ArithOp (..), Expr (..), Fault (..))
import A03.Ex10Bisect (Interval (..))
import A04.Ex08Render (render)
import A04.Ex09NumbersOrRanges (Domain (..), evalIn)
import A04.Ex10Unknowns
import TestKit

main :: IO ()
main = exercise $ do
  it "a number is a formula" $ number 5 `shouldBe` Lit 5
  it "combining formulas makes a larger formula" $ combine Add (Var "a") (Lit 1) `shouldBe` Arith Add (Var "a") (Lit 1)
  it "formulas are simplified on the way" $
    (combine Mul (Lit 6) (Lit 7), combine Add (Var "a") (Lit 0)) `shouldBe` (Lit 42, Var "a")
  it "an unknown stands for itself" $
    map (`readVar` unknowns ["a", "b"]) ["a", "b", "c"] `shouldBe` [Just (Var "a"), Just (Var "b"), Nothing]
  it "assignAll on numbers" $ valueOf "y" (assignAll steps numbers) `shouldBe` Right (Just 22)
  it "assignAll on ranges" $
    valueOf "y" (assignAll steps [("a", Interval 0 9)]) `shouldBe` Right (Just (Interval 2 20))
  it "assignAll on unknowns gives a formula" $
    fmap (fmap render) (valueOf "y" (assignAll steps (unknowns ["a"]))) `shouldBe` Right (Just "(a + 1) * 2")
  it "a later assignment sees the earlier ones" $
    fmap (fmap (evalIn numbers)) (valueOf "a" (assignAll [("a", plus (Var "a") 1), ("a", plus (Var "a") 1)] (unknowns ["a"])))
      `shouldBe` Right (Just (Right 12))
  it "a missing variable is a fault" $
    fmap (const ()) (assignAll [("y", Var "z")] (unknowns ["a"])) `shouldBe` Left (Unbound "z")
  it "putting numbers into the formula gives the same as running on numbers" $
    [ (a, b)
    | a <- [-3 .. 3],
      b <- [-3 .. 3],
      let inputs = [("a", a), ("b", b)] :: Store Int,
      let formula = valueOf "a" (assignAll swap (unknowns ["a", "b"])),
      fmap (fmap (evalIn inputs)) formula /= fmap (fmap Right) (valueOf "a" (assignAll swap inputs))
    ]
      `shouldBe` []
  where
    valueOf :: Name -> Either Fault (Store v) -> Either Fault (Maybe v)
    valueOf name = fmap (readVar name)
    plus e n = Arith Add e (Lit n)
    numbers = [("a", 10)] :: Store Int
    steps = [("x", plus (Var "a") 1), ("y", Arith Mul (Var "x") (Lit 2))]
    swap =
      [ ("a", Arith Add (Var "a") (Var "b")),
        ("b", Arith Sub (Var "a") (Var "b")),
        ("a", Arith Sub (Var "a") (Var "b"))
      ]
