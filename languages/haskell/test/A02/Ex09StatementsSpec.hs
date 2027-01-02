{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A01.Ex10Store (readVar)
import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), Fault (..), RelOp (..))
import A02.Ex09Statements
import TestKit

main :: IO ()
main = exercise $ do
  it "no statements leave the store as it was" $ valueOf "x" (run [] [("x", 1)]) `shouldBe` Right (Just 1)
  it "an assignment" $ valueOf "x" (run ["x" := Lit 5] []) `shouldBe` Right (Just 5)
  it "statements run in order" $
    valueOf "y" (run ["x" := Lit 5, "y" := plus (Var "x") 1, "x" := Lit 0] []) `shouldBe` Right (Just 6)
  it "an if takes the first block when the condition holds" $
    valueOf "x" (run [If (Rel Lt (Lit 1) (Lit 2)) ["x" := Lit 10] ["x" := Lit 20]] []) `shouldBe` Right (Just 10)
  it "an if takes the second block otherwise" $
    valueOf "x" (run [If (Rel Lt (Lit 2) (Lit 1)) ["x" := Lit 10] ["x" := Lit 20]] []) `shouldBe` Right (Just 20)
  it "statements after an if still run" $
    valueOf "x" (run [If (Rel Eq (Lit 1) (Lit 1)) ["x" := Lit 1] [], "x" := plus (Var "x") 1] [])
      `shouldBe` Right (Just 2)
  it "a while whose condition is false never runs" $
    valueOf "x" (run [While (Rel Lt (Var "x") (Lit 0)) ["x" := Lit 99]] [("x", 7)]) `shouldBe` Right (Just 7)
  it "a while runs until its condition is false" $
    valueOf "total" (run sumTo [("n", 100)]) `shouldBe` Right (Just 5050)
  it "an assert that holds changes nothing" $
    valueOf "x" (run [Assert (Rel Lt (Var "x") (Lit 9)), "x" := plus (Var "x") 1] [("x", 1)])
      `shouldBe` Right (Just 2)
  it "an assert that fails stops the program" $
    run ["x" := Lit 9, Assert (Rel Lt (Var "x") (Lit 9)), "x" := Lit 0] []
      `shouldBe` Left (AssertFailed (Rel Lt (Var "x") (Lit 9)))
  it "a failure inside a loop stops the program" $
    run [While (Rel Eq (Lit 0) (Lit 0)) ["n" := plus (Var "n") 1, Assert (Rel Lt (Var "n") (Lit 50))]] [("n", 0)]
      `shouldBe` Left (AssertFailed (Rel Lt (Var "n") (Lit 50)))
  it "reading a variable that has no value is a fault" $
    [ run ["x" := Var "a"] [],
      run [If (Rel Eq (Var "b") (Lit 0)) [] []] [],
      run [While (Rel Eq (Var "c") (Lit 0)) []] [],
      run [Assert (Rel Eq (Var "d") (Lit 0))] []
    ]
      `shouldBe` map (Left . Unbound) ["a", "b", "c", "d"]
  where
    valueOf name = fmap (readVar name)
    plus e n = Arith Add e (Lit n)
    sumTo =
      [ "total" := Lit 0,
        While
          (Rel Lt (Lit 0) (Var "n"))
          ["total" := Arith Add (Var "total") (Var "n"), "n" := Arith Sub (Var "n") (Lit 1)]
      ]
