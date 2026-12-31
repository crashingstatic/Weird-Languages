module Main (main) where

import A02.Ex08Expressions (ArithOp (..), Expr (..), Fault (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A04.Ex08Render (Render (..))
import A05.Ex09RandomPrograms ()
import Capstone.M1Load
import LawKit
import Slowly
import Test.QuickCheck (Property, choose, forAll, (===))
import TestKit

main :: IO ()
main = exercise $ do
  it "loads a program" $
    load "input n; x = n + 1; y = x * 2;"
      `shouldBe` Right (Program ["n"] ["x" := Arith Add (Var "n") (Lit 1), "y" := Arith Mul (Var "x") (Lit 2)])
  it "loads every random program" $ obeys (\p -> load (render p) === Right p)
  it "rejects a text that isn't a program" $ load "input n; x = ;" `shouldBe` Left NotAProgram
  it "names a variable that was never assigned" $ load "input n; x = n * (2 - m);" `shouldBe` Left (Unassigned "m")
  it "names the first one" $ load "x = p; y = q;" `shouldBe` Left (Unassigned "p")
  it "the left side of an operator comes first" $ load "x = p + q;" `shouldBe` Left (Unassigned "p")
  it "an assignment can't use its own variable" $ load "x = x + 1;" `shouldBe` Left (Unassigned "x")
  it "checks the condition of an assert" $ load "assert(0 < x);" `shouldBe` Left (Unassigned "x")
  it "checks the condition of an if before its blocks" $ load "if (x < 1) { y = z; }" `shouldBe` Left (Unassigned "x")
  it "checks the condition of a while" $ load "while (x < 1) { x = 1; }" `shouldBe` Left (Unassigned "x")
  it "checks inside both blocks of an if" $ do
    load "if (0 < 1) { y = z; }" `shouldBe` Left (Unassigned "z")
    load "if (0 < 1) { } else { y = z; }" `shouldBe` Left (Unassigned "z")
  it "checks inside the block of a while" $ load "while (0 < 1) { y = z; }" `shouldBe` Left (Unassigned "z")
  it "a variable assigned on both sides has a value afterwards" $
    loads "input n; if (n < 1) { x = 1; } else { x = 2; } y = x;" `shouldBe` True
  it "a variable assigned on one side may not have one" $ do
    load "input n; if (n < 1) { x = 1; } y = x;" `shouldBe` Left (Unassigned "x")
    load "input n; if (n < 1) { } else { x = 1; } y = x;" `shouldBe` Left (Unassigned "x")
  it "a variable assigned in a loop may not have one, because the loop may not run" $
    load "input n; while (n < 1) { x = 1; n = n + x; } y = x;" `shouldBe` Left (Unassigned "x")
  it "a program that loads never reads a variable without a value" $ obeys neverUnbound
  where
    loads text = either (const False) (const True) (load text)
    obeys :: (Program -> Property) -> Expectation
    obeys = holds

    -- Take away the input b. Some of these programs are still fine, and some aren't.
    neverUnbound (Program _ statements) = forAll (choose (0, 9)) $ \a ->
      case load (render (Program ["a"] statements)) of
        Left _ -> True === True
        Right p -> case slowly 30 (body p) [("a", a)] of
          Just (_, Left (Unbound name)) -> Left name === Right ()
          _ -> True === True
