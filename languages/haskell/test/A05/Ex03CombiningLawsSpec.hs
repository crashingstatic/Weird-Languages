module Main (main) where

import A04.Ex02CombineTwo (Spread (..))
import A05.Ex03CombiningLaws
import LawKit
import TestKit

main :: IO ()
main = exercise $ do
  it "your <> is associative" $ holds (associative (<>))
  it "your mempty is its identity" $ holds (identity (<>) mempty)
  it "your <> is commutative too" $ holds (commutative (<>))
  it "associative catches taking averages" $ catchesABug (associative average)
  it "associative catches adding up the widths" $ catchesABug (associative widths)
  it "identity catches a wrong empty value" $ catchesABug (identity (<>) (Spread 0 0))
  it "identity catches an op that loses its left side" $ catchesABug (identity losesLeft NoNumbers)
  it "identity catches an op that loses its right side" $ catchesABug (identity (flip losesLeft) NoNumbers)
  it "commutative catches an op that keeps the outer ends" $ catchesABug (commutative outer)
  it "the other two laws can't see anything wrong with it" $
    holds (\a b c -> associative outer a b c && identity outer NoNumbers a)
  where
    average (Spread a b) (Spread c d) = Spread ((a + c) `div` 2) ((b + d) `div` 2)
    average a b = a <> b
    widths (Spread a b) (Spread c d) = Spread (min a c) (min a c + 2 * (b - a) + (d - c))
    widths a b = a <> b
    losesLeft _ NoNumbers = NoNumbers
    losesLeft a b = a <> b
    outer (Spread a _) (Spread _ d) = Spread a d
    outer a b = a <> b
