module Main (main) where

import A04.Ex02CombineTwo (Spread)
import A04.Ex07ManyAnswersOnePass (Stats, statsOf)
import A05.Ex03CombiningLaws ()
import A05.Ex05CheckAnyMonoid
import Data.List (nub, sort)
import Data.Monoid (Any (..), Sum (..))
import LawKit
import Test.QuickCheck
import TestKit

-- A Monoid that can be broken in three ways.
newtype Difference = Difference Int deriving (Eq, Show)

instance Semigroup Difference where Difference a <> Difference b = Difference (a - b)

instance Monoid Difference where mempty = Difference 0

newtype KeepLeft = KeepLeft Int deriving (Eq, Show)

instance Semigroup KeepLeft where a <> _ = a

instance Monoid KeepLeft where mempty = KeepLeft 0

newtype KeepRight = KeepRight Int deriving (Eq, Show)

instance Semigroup KeepRight where _ <> b = b

instance Monoid KeepRight where mempty = KeepRight 0

main :: IO ()
main = exercise $ do
  it "lists obey the laws" $ holds (\a b c -> brokenLaws (a :: [Int]) b c === [])
  it "Spread obeys the laws" $ holds (\a b c -> brokenLaws (a :: Spread) b c === [])
  it "Sum Int and Any obey the laws" $
    holds (\(a, x) (b, y) (c, z) -> brokenLaws (Sum (a :: Int)) (Sum b) (Sum c) ++ brokenLaws (Any x) (Any y) (Any z) === [])
  it "Stats obeys the laws" $
    holds (\a b c -> brokenLaws (statsOf (a :: [Int]) :: Stats) (statsOf (b :: [Int])) (statsOf (c :: [Int])) === [])
  it "finds that keeping the left one breaks the left identity" $ allBroken KeepLeft `shouldBe` ["left identity"]
  it "finds that keeping the right one breaks the right identity" $ allBroken KeepRight `shouldBe` ["right identity"]
  it "finds two broken laws for subtraction" $ allBroken Difference `shouldBe` ["associative", "left identity"]
  it "reports several broken laws in order" $
    brokenLaws (Difference 1) (Difference 2) (Difference 3) `shouldBe` ["associative", "left identity"]
  it "proof breaks one of the laws for Sum Double" $
    (let (a, b, c) = proof in brokenLaws (Sum a) (Sum b) (Sum c)) `shouldBe` ["associative"]
  where
    allBroken :: (Eq a, Monoid a) => (Int -> a) -> [String]
    allBroken make =
      sort (nub (concat [brokenLaws (make a) (make b) (make c) | (a, b, c) <- samples 50 arbitrary]))
