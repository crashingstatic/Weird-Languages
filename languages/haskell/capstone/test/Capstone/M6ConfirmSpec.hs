{-# LANGUAGE DataKinds #-}

module Main (main) where

import A02.Ex08Expressions (Cond (..), Expr (..), Fault (..), RelOp (..))
import A02.Ex09Statements (Program (..))
import A03.Ex10Bisect (Interval (..))
import A06.Ex10ParsePrograms (parseProgram)
import A07.Ex08OrdinaryMachine (runOrdinary)
import A08.Ex08ConfirmedFindings (report)
import Capstone.M3Paths (Path (..))
import Capstone.M6Confirm
import Data.List (isPrefixOf)
import TestKit

main :: IO ()
main = exercise $ do
  it "predicts the inputs of a crash" $ predict bytes oneInput (Path [Rel Eq n (Lit 3)] [] (Just failing)) `shouldBe` Just ([3], failing)
  it "predicts nothing for a path that ends well" $ predict bytes oneInput (Path [Rel Eq n (Lit 3)] [] Nothing) `shouldBe` Nothing
  it "predicts nothing if no inputs lead there" $ predict bytes oneInput (Path [Rel Eq n (Lit 300)] [] (Just failing)) `shouldBe` Nothing
  it "the values are in the order of the inputs, and every input has one" $
    predict (Interval 4 4) (program "input z, a, m;") (Path [] [] (Just failing)) `shouldBe` Just ([4, 4, 4], failing)
  it "different inputs don't get mixed up" $ do
    let values equations = fst <$> predict bytes (Program ["z", "a", "m"] []) (Path equations [] (Just failing))
        [z, a, m] = [Rel Eq (Var name) (Lit value) | (name, value) <- [("z", 1), ("a", 2), ("m", 3)]]
    map values [[z, a, m], [m, a, z], [a, z, m]] `shouldBe` replicate 3 (Just [1, 2, 3])
    -- Any value will do for the others.
    [fmap (!! 0) (values [z]), fmap (!! 1) (values [a]), fmap (!! 2) (values [m])] `shouldBe` [Just 1, Just 2, Just 3]
  it "the shortest path comes first" $
    predictions bytes 9 (program "input n; if (n < 5) { if (n < 4) { assert(n != 3); } } else { assert(n != 9); }")
      `shouldBe` [([9], Rel Ne n (Lit 9)), ([3], Rel Ne n (Lit 3))]
  it "a crash with one more decision than allowed isn't predicted" $ do
    predictions bytes 2 (program "input n; if (n < 5) { assert(n != 3); }") `shouldBe` [([3], Rel Ne n (Lit 3))]
    predictions bytes 1 (program "input n; if (n < 5) { assert(n != 3); }") `shouldBe` []
  it "a program that always crashes needs no inputs" $ predictions bytes 9 (program "assert(1 < 0);") `shouldBe` [([], Rel Lt (Lit 1) (Lit 0))]
  it "replays a crash that's real" $ (fmap report <$> replay oneInput ([3], failing)) `shouldBe` Just (failing, "Crash confirmed: n = 3\n  assert(n != 3) failed")
  it "a wrong prediction doesn't become a finding" $ (fst <$> replay oneInput ([4], failing)) `shouldBe` Nothing
  it "keeps the first finding for each assert" $
    firstPerAssert [(failing, 'a'), (Rel Lt n n, 'b'), (failing, 'c'), (Rel Lt n n, 'd')] `shouldBe` "ab"
  it "finds the missing bounds check" $ do
    let copy = program "input len, off; if (len < 64) { if (off < 64) { end = off + len; assert(end <= 64); } }"
    [real copy crash | crash <- predictions bytes 9 copy] `shouldBe` [True]
    map (isPrefixOf "Crash confirmed: len = " . report) (findCrashes bytes 9 copy) `shouldBe` [True]
  it "finds nothing once the check is right" $
    map report (findCrashes bytes 9 (program "input len, off; if (len < 64) { if (off <= 64 - len) { end = off + len; assert(end <= 64); } }")) `shouldBe` []
  it "finds the loop that goes one too far" $
    map report (findCrashes bytes 200 (program "input len; if (len <= 64) { i = 0; while (i <= len) { assert(i < 64); i = i + 1; } }"))
      `shouldBe` ["Crash confirmed: len = 64\n  assert(i < 64) failed"]
  it "finds the crash behind 11 rounds of a loop and an equation" $
    map report (findCrashes bytes 40 (program "input n, key; i = 0; while (i < n) { i = i + 1; } if (key * key == 7 * n + 4) { assert(i != 11); }"))
      `shouldBe` ["Crash confirmed: n = 11, key = 9\n  assert(i != 11) failed"]
  it "reports two asserts once each, although many paths break them" $
    length (findCrashes bytes 20 (program "input n, m; i = 0; while (i < n) { i = i + 1; assert(m != i); } assert(m != n + 3);")) `shouldBe` 2
  it "the first crash is there before the search is over" $
    map report (take 1 (findCrashes bytes maxBound (program "input n; if (n < 5) { while (0 == 0) { } } else { assert(n != 9); }")))
      `shouldBe` ["Crash confirmed: n = 9\n  assert(n != 9) failed"]
  where
    bytes = Interval 0 255
    n = Var "n"
    failing = Rel Ne n (Lit 3)
    oneInput = program "input n; assert(n != 3);"
    program text = case parseProgram text of
      Just p -> p
      Nothing -> error ("the parser from 06/10 can't read this: " ++ text)
    real p (values, failed) = case runOrdinary (body p) (zip (inputs p) values) of
      Left (AssertFailed c) -> c == failed
      _ -> False
