module Main (main) where

import A02.Ex08Expressions (ArithOp (..), RelOp (..))
import A08.Ex05TypedTerms
import CompileKit
import LawKit
import Test.QuickCheck (Gen, chooseInt, elements, forAll, oneof)
import TestKit

main :: IO ()
main = exercise $ do
  it "a number" $ value 0 (Number 5) `shouldBe` 5
  it "a truth value, from the same function" $ value 0 (Truth True) `shouldBe` True
  it "the input" $ map (`value` Input) [3, 4] `shouldBe` [3, 4]
  it "math" $ value 10 (Math Sub Input (Math Mul (Number 2) (Number 3))) `shouldBe` 4
  it "a comparison" $ map (`value` Compare Lt Input (Number 2)) [1, 2] `shouldBe` [True, False]
  it "choose" $ map (`value` Choose (Compare Le Input (Number 5)) (Number 10) (Number 20)) [5, 6] `shouldBe` [10, 20]
  it "choose between truth values" $ value 0 (Choose (Truth False) (Truth False) (Truth True)) `shouldBe` True
  it "simplify works out what it can" $
    (simplify (Math Add (Number 1) (Number 2)), simplify (Compare Eq (Number 1) (Number 2))) `shouldBe` (Number 3, Truth False)
  it "simplify works inside other terms" $
    simplify (Choose (Compare Lt (Number 1) (Math Add (Number 1) (Number 1))) (Math Mul Input (Math Add (Number 3) (Number 4))) Input)
      `shouldBe` Math Mul Input (Number 7)
  it "simplify keeps what depends on the input" $
    simplify (Choose (Compare Lt Input (Math Add (Number 1) (Number 2))) (Math Add (Number 1) (Number 1)) Input)
      `shouldBe` Choose (Compare Lt Input (Number 3)) (Number 2) Input
  it "simplify doesn't change the value of random terms" $
    holds (forAll ((,) <$> chooseInt (-9, 9) <*> number 3) (\(input, t) -> value input (simplify t) == value input t))
  it "GHC accepts 1 + 2 < 3" $ compiles (snippet "Compare Lt (Math Add (Number 1) (Number 2)) (Number 3)")
  it "GHC rejects adding a truth value" $ isRejected "GHC-83865" (snippet "Math Add (Number 1) (Truth True)")
  it "GHC rejects comparing two comparisons" $
    isRejected "GHC-83865" (snippet "Compare Eq (Compare Lt (Number 1) (Number 2)) (Truth True)")
  it "GHC rejects choosing by the input" $ isRejected "GHC-83865" (snippet "Choose Input (Number 2) (Number 3)")
  it "GHC rejects a choice between a number and a truth value" $
    isRejected "GHC-83865" (snippet "Choose (Truth True) (Number 2) (Truth False)")
  where
    snippet code = ["import A02.Ex08Expressions", "import A08.Ex05TypedTerms", "x = " ++ code]

-- | A random term that gives a number, with at most this many levels below it.
number :: Int -> Gen (Term Int)
number 0 = oneof [Number <$> chooseInt (-9, 9), pure Input]
number n =
  oneof
    [ number 0,
      Math <$> elements [Add, Sub, Mul] <*> number (n - 1) <*> number (n - 1),
      Choose <$> truth (n - 1) <*> number (n - 1) <*> number (n - 1)
    ]

-- | A random term that gives a truth value.
truth :: Int -> Gen (Term Bool)
truth 0 = Truth <$> elements [True, False]
truth n =
  oneof
    [ Compare <$> elements [Lt, Le, Eq, Ne] <*> number (n - 1) <*> number (n - 1),
      Choose <$> truth (n - 1) <*> truth (n - 1) <*> truth (n - 1)
    ]
