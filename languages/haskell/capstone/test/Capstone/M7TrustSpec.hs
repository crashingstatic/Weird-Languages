module Main (main) where

import A02.Ex08Expressions (Cond (..), Expr (..), RelOp (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A03.Ex10Bisect (Interval (..))
import A05.Ex09RandomPrograms ()
import Capstone.M6Confirm (predictions)
import Capstone.M7Trust
import LawKit
import Tame
import Test.QuickCheck (Property, discard)
import TestKit

main :: IO ()
main = exercise $ do
  it "your tool is never wrong" $ accepts (everyCrashIsReal yours)
  it "your tool misses nothing" $ accepts (noCrashIsMissed yours)
  it "everyCrashIsReal accepts a tool that finds nothing" $ accepts (everyCrashIsReal (const []))
  it "everyCrashIsReal catches inputs that are off by one" $ rejects (everyCrashIsReal (wrong (\(values, c) -> (map (+ 1) values, c))))
  it "everyCrashIsReal catches inputs in the wrong order" $ rejects (everyCrashIsReal (wrong (\(values, c) -> (reverse values, c))))
  it "everyCrashIsReal catches blaming the wrong assert" $
    rejects (everyCrashIsReal (\p -> [(values, last (asserts (body p))) | (values, _) <- yours p]))
  it "everyCrashIsReal catches one wrong prediction among right ones" $
    rejects (everyCrashIsReal (\p -> if null (yours p) then [] else yours p ++ [([0, 0], c) | c <- take 1 (asserts (body p))]))
  it "noCrashIsMissed accepts a tool that also cries wolf" $
    accepts (noCrashIsMissed (\p -> [([99, 99], c) | c <- asserts (body p)]))
  it "noCrashIsMissed catches a tool that finds nothing" $ rejects (noCrashIsMissed (const []))
  it "noCrashIsMissed catches stopping after the first crash" $ rejects (noCrashIsMissed (take 1 . yours))
  it "noCrashIsMissed catches stopping three decisions early" $ rejects (noCrashIsMissed (predictions smallRange (smallDepth - 3)))
  it "noCrashIsMissed catches leaving out the largest inputs" $ rejects (noCrashIsMissed (predictions (Interval 0 11) smallDepth))
  it "noCrashIsMissed catches leaving out loops" $ rejects (noCrashIsMissed (\p -> yours p {body = withoutLoops (body p)}))
  it "noCrashIsMissed catches a tool that thinks all inputs are equal" $
    rejects (noCrashIsMissed (\p -> [([n, n], c) | n <- [0 .. 15], Just c <- [realCrash p [n, n]]]))
  where
    yours = predictions smallRange smallDepth
    wrong change = map change . yours
    accepts, rejects :: (Program -> Property) -> Expectation
    accepts = holds . tame
    rejects = catchesABug . tame
    tame law p = if isTame p then law p else discard

    asserts :: [Stmt] -> [Cond]
    asserts = concatMap $ \statement -> case statement of
      Assert c -> [c]
      If _ yes no -> asserts yes ++ asserts no
      While _ block -> asserts block
      _ -> []
    withoutLoops = concatMap $ \statement -> case statement of
      While (Rel op x y) _ -> [Assert (Rel op x y) | False]
      If c yes no -> [If c (withoutLoops yes) (withoutLoops no)]
      other -> [other]
