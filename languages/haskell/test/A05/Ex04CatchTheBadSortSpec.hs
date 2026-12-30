module Main (main) where

import A05.Ex04CatchTheBadSort
import Data.List (group, insert, nub, sort)
import LawKit
import TestKit

main :: IO ()
main = exercise $ do
  it "accepts Haskell's sort" $ holds (sortLaw sort)
  it "accepts another correct sort" $ holds (sortLaw (foldr insert []))
  it "catches one that does nothing" $ catchesABug (sortLaw id)
  it "catches one that always gives []" $ catchesABug (sortLaw (const []))
  it "catches one that sorts the wrong way" $ catchesABug (sortLaw (reverse . sort))
  it "catches one that drops repeated numbers" $ catchesABug (sortLaw (nub . sort))
  it "catches one that adds a number" $ catchesABug (sortLaw (\xs -> sort (take 1 xs ++ xs)))
  it "catches one that makes up its own numbers" $ catchesABug (sortLaw (\xs -> [1 .. length xs]))
  it "catches one that mixes up how often each number occurs" $ catchesABug (sortLaw (concat . moveOne . group . sort))
  it "catches one that only sorts short lists" $ catchesABug (sortLaw (\xs -> if length xs > 15 then xs else sort xs))
  where
    -- [1, 1, 2] becomes [1, 2, 2]: the same length, and the same numbers in it.
    moveOne ((_ : b : as) : (c : cs) : rest) = (b : as) : (c : c : cs) : rest
    moveOne (run : rest) = run : moveOne rest
    moveOne [] = []
