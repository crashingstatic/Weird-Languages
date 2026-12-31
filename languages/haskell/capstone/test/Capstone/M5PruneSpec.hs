module Main (main) where

import A02.Ex08Expressions (Cond (..), Expr (..), RelOp (..))
import A02.Ex09Statements (Program (..))
import A03.Ex09TreeOfChoices (cutoff, dfs)
import A03.Ex10Bisect (Interval (..))
import A05.Ex09RandomPrograms ()
import A06.Ex10ParsePrograms (parseProgram)
import Capstone.M3Paths (Path (..), paths)
import Capstone.M4Solve (solve)
import Capstone.M5Prune
import LawKit
import Tame
import Test.QuickCheck (Property, discard, (===))
import TestKit

main :: IO ()
main = exercise $ do
  it "every input gets the range" $ ranges bytes (program "input a, b; c = 1;") `shouldBe` [("a", bytes), ("b", bytes)]
  it "drops a path whose conditions contradict each other" $
    map conditions (live bytes "input n; if (n < 5) { if (9 < n) { } }")
      `shouldBe` [[Rel Lt n (Lit 5), Rel Le n (Lit 9)], [Rel Le (Lit 5) n]]
  it "drops a path that no input in the range can take" $ length (live bytes "input n; if (300 < n) { }") `shouldBe` 1
  it "keeps it if the range is larger" $ length (live (Interval 0 1000) "input n; if (300 < n) { }") `shouldBe` 2
  it "keeps the paths that really crash" $ map crashed (live bytes "input n; assert(n != 3);") `shouldBe` [Nothing, Just (Rel Ne n (Lit 3))]
  it "eleven paths are left of a million" $
    length (live bytes ("input n; " ++ concat ["if (n < " ++ show k ++ ") { } " | k <- [1 .. 10 :: Int]] ++ concat ["if (n < " ++ show k ++ ") { } " | k <- [1 .. 10 :: Int]])) `shouldBe` 11
  it "the endless tree of a counting loop becomes finite" $
    length (live (Interval 0 40) "input n; i = 0; while (i < n) { i = i + 1; }") `shouldBe` 41
  it "a loop that nothing can enter isn't entered" $
    length (live bytes "input n; if (n < 5) { while (9 < n) { } }") `shouldBe` 2
  it "drops nothing else, in random programs" $ obeys sameWithoutPruning
  where
    bytes = Interval 0 255
    n = Var "n"
    live range = dfs . livePaths range . program
    program text = case parseProgram text of
      Just p -> p
      Nothing -> error ("the parser from 06/10 can't read this: " ++ text)
    obeys :: (Program -> Property) -> Expectation
    obeys = holds

    -- Explore everything first, and throw away what's impossible at the end.
    sameWithoutPruning p
      | not (isTame p) = discard
      | otherwise =
          dfs (cutoff 5 (livePaths small p))
            === [path | path <- dfs (cutoff 5 (paths (const True) p)), solve [(name, small) | name <- inputs p] (conditions path) /= Nothing]
    small = Interval 0 15
