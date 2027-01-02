{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), Fault (..), RelOp (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A03.Ex09TreeOfChoices (Tree (..), bfs, cutoff, dfs)
import A05.Ex09RandomPrograms ()
import A07.Ex10EveryPathMachine
import LawKit
import Slowly
import Test.QuickCheck (Property, choose, discard, forAll, (===))
import TestKit

main :: IO ()
main = exercise $ do
  it "a program without conditions has one path" $ paths (Program [] ["x" := Lit 1]) `shouldBe` Leaf (Path [] Nothing)
  it "an if goes both ways, true on the left" $
    paths (Program ["n"] [If p ["x" := Lit 1] []]) `shouldBe` Fork (Leaf (Path [(p, True)] Nothing)) (Leaf (Path [(p, False)] Nothing))
  it "a second if goes both ways after each side of the first" $
    dfs (paths (Program ["n"] [If p [] [], If q [] []]))
      `shouldBe` [Path [(p, x), (q, y)] Nothing | x <- [True, False], y <- [True, False]]
  it "an if inside an if only matters on that side" $
    dfs (paths (Program ["n"] [If p [If q [] []] []])) `shouldBe` [Path [(p, True), (q, True)] Nothing, Path [(p, True), (q, False)] Nothing, Path [(p, False)] Nothing]
  it "a failed assert ends its path, and the other goes on" $
    dfs (paths (Program ["n"] [Assert p, If q [] []]))
      `shouldBe` [Path [(p, True), (q, True)] Nothing, Path [(p, True), (q, False)] Nothing, Path [(p, False)] (Just p)]
  it "ten ifs in a row have 1024 paths" $ length (dfs (paths (Program ["n"] (replicate 10 (If p [] []))))) `shouldBe` 1024
  it "a loop makes the tree endless, and that's fine" $
    map (length . decisions) (take 5 (bfs (paths (Program ["n"] [While p []])))) `shouldBe` [1, 2, 3, 4, 5]
  it "even when the condition is always true" $ length (dfs (cutoff 20 (paths (Program [] [While (Rel Eq (Lit 0) (Lit 0)) []])))) `shouldBe` 20
  it "bfs finds a crash beside an endless loop" $
    take 1 [path | path@(Path _ (Just _)) <- bfs (paths (Program ["n"] [If p [While q []] [], Assert q]))]
      `shouldBe` [Path [(p, False), (q, False)] (Just q)]
  it "every real run is one of the paths" $ obeys isAPath
  where
    p = Rel Lt (Var "n") (Lit 5)
    q = Rel Eq (Arith Mul (Var "n") (Var "n")) (Lit 49)
    obeys :: (Program -> Property) -> Expectation
    obeys = holds

    -- Make the decisions of a real run, and see where they lead.
    isAPath program = forAll ((,) <$> choose (0, 9) <*> choose (0, 9)) $ \(x, y) ->
      case slowly 40 (body program) [("a", x), ("b", y)] of
        Nothing -> discard
        Just (made, end) -> follow (map snd made) (paths program) === Just (Path made (failed end))
    failed (Left (AssertFailed c)) = Just c
    failed _ = Nothing
    follow :: [Bool] -> Tree a -> Maybe a
    follow [] (Leaf a) = Just a
    follow (True : rest) (Fork left _) = follow rest left
    follow (False : rest) (Fork _ right) = follow rest right
    follow _ _ = Nothing
