module Main (main) where

import A01.Ex10Store (readVar)
import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..))
import A03.Ex09TreeOfChoices (Tree (..), bfs, cutoff, dfs)
import A04.Ex06MapTheTree ()
import A06.Ex10ParsePrograms (parseProgram)
import Capstone.M3Paths
import TestKit

main :: IO ()
main = exercise $ do
  it "a program without conditions has one path" $
    [(conditions p, readVar "x" (final p), crashed p) | p <- dfs (from "input n; x = n + 1;")]
      `shouldBe` [([], Just (Arith Add n (Lit 1)), Nothing)]
  it "every input starts as its own name" $
    [(readVar "n" (final p), readVar "m" (final p)) | p <- dfs (from "input n, m;")] `shouldBe` [(Just n, Just (Var "m"))]
  it "an assert on an input can hold or fail" $
    fmap (\p -> (conditions p, crashed p)) (from "input n; assert(n < 5);")
      `shouldBe` Fork (Leaf ([small], Nothing)) (Leaf ([large], Just small))
  it "a loop on an input has endless paths" $
    map (length . conditions) (take 5 (bfs (from "input n; i = 0; while (i < n) { i = i + 1; }"))) `shouldBe` [1, 2, 3, 4, 5]
  it "each way round a loop has its own condition" $
    map conditions (take 1 (drop 2 (bfs (from "input n; i = 0; while (i < n) { i = i + 1; }"))))
      `shouldBe` [[Rel Lt (Lit 0) n, Rel Lt (Lit 1) n, Rel Le n (Lit 2)]]
  it "a loop that never ends has no paths, and can be cut off" $
    length (dfs (cutoff 50 (from "while (0 == 0) { }"))) `shouldBe` 0
  it "crashes leaves out the paths that end well" $
    map crashed (crashes (from "input n; if (n < 5) { assert(n != 3); } else { }")) `shouldBe` [Just (Rel Ne n (Lit 3))]
  it "crashes gives the shortest path first" $
    map (length . conditions) (crashes (from "input n; if (n < 5) { if (n < 4) { assert(n != 3); } } else { assert(n != 9); }")) `shouldBe` [2, 3]
  it "crashes finds a crash beside an endless loop" $
    map conditions (take 1 (crashes (from "input n; if (n < 5) { while (0 == 0) { } } else { assert(n != 9); }")))
      `shouldBe` [[large, Rel Eq n (Lit 9)]]
  it "crashes gives the first few of endlessly many" $
    map (length . conditions) (take 3 (crashes (from "input n; i = 0; while (i < n) { i = i + 1; } assert(n < 9);"))) `shouldBe` [2, 3, 4]
  it "a path is dropped if its conditions can't hold" $
    map conditions (dfs (paths (notElem small) (program "input n; if (n < 5) { }"))) `shouldBe` [[large]]
  where
    n = Var "n"
    small = Rel Lt n (Lit 5)
    large = Rel Le (Lit 5) n
    from = paths (const True) . program
    program text = case parseProgram text of
      Just p -> p
      Nothing -> error ("the parser from 06/10 can't read this: " ++ text)
