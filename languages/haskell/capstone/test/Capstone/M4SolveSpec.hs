module Main (main) where

import A01.Ex10Store (Store, readVar)
import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..), evalCond)
import A03.Ex10Bisect (Interval (..), Verdict (..))
import A05.Ex09RandomPrograms (conds)
import Capstone.M4Solve
import Data.List (sort)
import LawKit
import Test.QuickCheck (Gen, Property, chooseInt, counterexample, elements, forAll, vectorOf, (===))
import TestKit

main :: IO ()
main = exercise $ do
  it "judges less than" $ map (judging Lt) [(0, 5, 6, 9), (0, 5, 5, 9), (5, 9, 0, 5), (5, 9, 0, 6)] `shouldBe` [Always, Unsure, Never, Unsure]
  it "judges less than or equal" $ map (judging Le) [(0, 5, 5, 9), (0, 5, 4, 9), (6, 9, 0, 5), (5, 9, 0, 5)] `shouldBe` [Always, Unsure, Never, Unsure]
  it "judges equal" $ map (judging Eq) [(3, 3, 3, 3), (3, 4, 3, 4), (0, 5, 6, 9), (6, 9, 0, 5), (0, 5, 5, 9)] `shouldBe` [Always, Unsure, Never, Never, Unsure]
  it "judges not equal" $ map (judging Ne) [(3, 3, 3, 3), (3, 4, 3, 4), (0, 5, 6, 9)] `shouldBe` [Never, Unsure, Always]
  it "judges formulas" $ do
    judge [("a", Interval 0 5), ("b", Interval 0 5)] (Rel Lt (a .+ b) (Lit 11)) `shouldBe` Always
    judge [("a", Interval 0 5), ("b", Interval 0 5)] (Rel Eq (a .* b) (Lit 26)) `shouldBe` Never
  it "Always and Never are right for every choice of values" $ rightFor (forAll boxAndCond judgeIsRight)
  it "without conditions, any values will do" $ (inside (bytes "ab") <$> solve (bytes "ab") []) `shouldBe` Just True
  it "finds the only number that works" $ solve (bytes "a") [Rel Eq (a .* a) (Lit 49)] `shouldBe` Just [("a", 7)]
  it "all conditions must hold" $
    solve (bytes "a") [Rel Lt (Lit 6) a, Rel Lt a (Lit 9), Rel Ne a (Lit 7)] `shouldBe` Just [("a", 8)]
  it "finds the factors of 60491" $
    (sort . map snd <$> solve (bytes "ab") [Rel Eq (a .* b) (Lit 60491)]) `shouldBe` Just [241, 251]
  it "says that 65521 has no factors in this range" $ solve (bytes "ab") [Rel Eq (a .* b) (Lit 65521)] `shouldBe` Nothing
  it "finds four numbers in increasing order with a given sum" $ do
    let conditions = [Rel Eq (a .+ b .+ c .+ d) (Lit 600), Rel Lt a b, Rel Lt b c, Rel Lt c d]
    (check (bytes "abcd") conditions <$> solve (bytes "abcd") conditions) `shouldBe` Just []
  it "a range can have negative numbers" $
    solve [("a", Interval (-128) 127)] [Rel Eq (a .* a) (Lit 81), Rel Lt a (Lit 0)] `shouldBe` Just [("a", -9)]
  it "each input has its own range" $
    (sort <$> solve [("a", Interval 0 9), ("b", Interval 20 29)] [Rel Eq (a .+ b) (Lit 38)]) `shouldBe` Just [("a", 9), ("b", 29)]
  it "an empty range has no solution" $ do
    solve [("a", Interval 0 9), ("b", Interval 5 4)] [Rel Lt a (Lit 5)] `shouldBe` Nothing
    solve [("b", Interval 5 4)] [] `shouldBe` Nothing
  it "a billion numbers are no problem" $
    solve [("a", Interval 0 1000000000)] [Rel Eq (a .* a) (Lit 250000003000000009)] `shouldBe` Just [("a", 500000003)]
  it "inputs that no condition mentions cost nothing" $
    solve (bytes "abcdefghij") [Rel Eq (a .* a) (Lit 2)] `shouldBe` Nothing
  it "agrees with trying everything" $ rightFor (forAll (vectorOf 2 (conds ["a", "b"])) likeTryingAll)
  where
    [a, b, c, d] = [Var "a", Var "b", Var "c", Var "d"]
    x .+ y = Arith Add x y
    x .* y = Arith Mul x y
    bytes names = [([name], Interval 0 255) | name <- names]
    judging op (p, q, r, s) = judge [("a", Interval p q), ("b", Interval r s)] (Rel op a b)
    rightFor :: Property -> Expectation
    rightFor = holds

    boxAndCond :: Gen (Store Interval, Cond)
    boxAndCond = (,) <$> traverse range ["a", "b"] <*> conds ["a", "b"]
    range name = do
      low <- chooseInt (-4, 4)
      width <- elements [0, 0, 1, 2, 3]
      pure (name, Interval low (low + width))
    judgeIsRight (box, condition) =
      counterexample ("really: " ++ show answers) $ case judge box condition of
        Always -> and answers === True
        Never -> or answers === False
        -- For single numbers there's nothing to be unsure about.
        Unsure -> all (\(_, Interval low high) -> low == high) box === False
      where
        answers = [evalCond values condition == Right True | values <- choices box]
    likeTryingAll conditions = case solve box conditions of
      Nothing -> [values | values <- choices box, null (check box conditions values)] === []
      Just values -> check box conditions values === []
      where
        box = [("a", Interval 0 7), ("b", Interval (-3) 4)]

    choices box = traverse (\(name, Interval low high) -> [(name, n) | n <- [low .. high]]) box
    inside box values = and [maybe False (\n -> low <= n && n <= high) (readVar name values) | (name, Interval low high) <- box]
    -- What's wrong with this solution?
    check box conditions values =
      ["not in range: " ++ show values | not (inside box values)]
        ++ [show condition ++ " is false for " ++ show values | condition <- conditions, evalCond values condition /= Right True]
