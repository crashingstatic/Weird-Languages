{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A02.Ex08Expressions (Cond (..), Expr (..), RelOp (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A05.Ex09RandomPrograms ()
import A07.Ex09CoverageMachine
import Data.List (nub)
import LawKit
import Slowly
import Test.QuickCheck (Property, choose, discard, forAll, (===))
import TestKit

main :: IO ()
main = exercise $ do
  it "coverage records which way an if went" $
    map (coverage (Program ["n"] [If small [] []])) [[1], [9]] `shouldBe` [[(small, True)], [(small, False)]]
  it "coverage records each decision once, in the order it was first made" $
    coverage (Program ["n"] [Assert big, While small ["n" := Lit 9], If small [] []]) [2] `shouldBe` [(big, True), (small, True), (small, False)]
  it "a failed assert is a decision too, and the last one" $
    coverage (Program ["n"] [If small [] [], Assert big, While small []]) [0] `shouldBe` [(small, True), (big, False)]
  it "what came before a missing variable is kept" $
    coverage (Program ["n"] [If small [] [], "n" := Var "z"]) [1] `shouldBe` [(small, True)]
  it "inputs get their values in order" $
    coverage (Program ["m", "n"] [If small [] []]) [9, 1] `shouldBe` [(small, True)]
  it "coverage agrees with a second interpreter on random programs" $ obeys agrees
  it "branches lists both ways of every condition, once" $
    sameItems (branches [If small [While big []] [Assert small], "n" := Lit 1]) [(small, True), (small, False), (big, True), (big, False)]
      `shouldBe` True
  it "missed gives the branches that no input takes" $
    sameItems (missed (Program ["n"] [If small [Assert big] []]) [[1], [2]]) [(big, False), (small, False)] `shouldBe` True
  it "one more input can cover them" $ missed (Program ["n"] [If small [Assert big] []]) [[1], [9], [0]] `shouldBe` []
  it "every tenth key misses one branch of the vault" $ map snd (missed vault everyTenth) `shouldBe` [True]
  it "vaultKey takes it" $ missed vault ([vaultKey] : everyTenth) `shouldBe` []
  where
    small = Rel Lt (Var "n") (Lit 5)
    big = Rel Le (Lit 1) (Var "n")
    everyTenth = [[n] | n <- [0, 10 .. 200]]
    sameItems xs ys = length xs == length ys && all (`elem` ys) xs
    obeys :: (Program -> Property) -> Expectation
    obeys = holds
    agrees program = forAll ((,) <$> choose (0, 9) <*> choose (0, 9)) $ \(x, y) ->
      case slowly 100 (body program) [("a", x), ("b", y)] of
        Nothing -> discard
        Just (decisions, _) -> coverage program [x, y] === nub decisions
