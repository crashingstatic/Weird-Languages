{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A01.Ex10Store (Store, readVar)
import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), Fault (..), RelOp (..))
import A02.Ex09Statements (Program (..), Stmt (..), run)
import A05.Ex09RandomPrograms ()
import A07.Ex08OrdinaryMachine
import LawKit
import Slowly
import Test.QuickCheck (Property, choose, discard, forAll, (===))
import TestKit

main :: IO ()
main = exercise $ do
  it "assignments" $ result "b" ["b" := Arith Add a (Lit 3), "b" := Arith Mul (Var "b") (Lit 2)] `shouldBe` Right (Just 10)
  it "a missing variable is a fault" $ result "b" ["b" := Var "z"] `shouldBe` Left (Unbound "z")
  it "an if" $ result "b" [If (Rel Lt a (Lit 5)) ["b" := Lit 1] ["b" := Lit 2]] `shouldBe` Right (Just 1)
  it "a loop" $ result "a" [While (Rel Lt a (Lit 100)) ["a" := Arith Mul a (Lit 3)]] `shouldBe` Right (Just 162)
  it "an assert that fails is a fault" $ result "b" [Assert zero, "b" := Lit 1] `shouldBe` Left (AssertFailed zero)
  it "nothing happens after a fault" $ result "b" [Assert zero, While (Rel Eq a a) []] `shouldBe` Left (AssertFailed zero)
  it "10,000 rounds of a loop" $ result "a" [While (Rel Lt a (Lit 10002)) ["a" := Arith Add a (Lit 1)]] `shouldBe` Right (Just 10002)
  it "agrees with `run` from 02/09 on random programs" $ obeys agrees
  where
    a = Var "a"
    zero = Rel Eq a (Lit 0)
    result name statements = fmap (readVar name) (runOrdinary statements [("a", 2)])
    obeys :: (Program -> Property) -> Expectation
    obeys = holds

    -- Programs that take more than 200 decisions are skipped. They may never end.
    agrees program = forAll (choose (0, 9)) $ \x ->
      let store = [("a", x), ("b", 3)] :: Store Int
       in if finishes 200 (body program) store then runOrdinary (body program) store === run (body program) store else discard
