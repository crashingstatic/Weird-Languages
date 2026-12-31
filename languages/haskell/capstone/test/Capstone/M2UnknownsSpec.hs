module Main (main) where

import A01.Ex10Store (readVar)
import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), Fault (..), RelOp (..), evalCond, evalExpr)
import A02.Ex09Statements (Program (..), Stmt (..))
import A03.Ex09TreeOfChoices (Tree (..), cutoff, dfs)
import A04.Ex06MapTheTree ()
import A04.Ex10Unknowns (unknowns)
import A05.Ex09RandomPrograms ()
import A06.Ex10ParsePrograms (parseProgram)
import Capstone.M2Unknowns
import Data.List (sort)
import LawKit
import Slowly
import Test.QuickCheck (Property, choose, discard, forAll, (===))
import TestKit

main :: IO ()
main = exercise $ do
  it "a variable holds a formula of the inputs" $
    ends "y" (from "x = a + 1; y = x * 2;") `shouldBe` [Just (Arith Mul (Arith Add (Var "a") (Lit 1)) (Lit 2))]
  it "what doesn't depend on an input is still a number" $ ends "y" (from "x = 2; y = x + 3;") `shouldBe` [Just (Lit 5)]
  it "an if on an unknown goes both ways, true on the left" $
    fmap conditions (from "if (a < 5) { }") `shouldBe` Fork (Leaf [a <. 5]) (Leaf [Rel Le (Lit 5) (Var "a")])
  it "each side has its own store" $ ends "x" (from "x = 0; if (a < 5) { x = 1; } y = x;") `shouldBe` [Just (Lit 1), Just (Lit 0)]
  it "conditions are about the inputs, not about other variables" $
    map conditions (dfs (from "x = a + 1; if (x < 5) { a = 0; }"))
      `shouldBe` [[Rel Lt (Arith Add (Var "a") (Lit 1)) (Lit 5)], [Rel Le (Lit 5) (Arith Add (Var "a") (Lit 1))]]
  it "conditions are in the order in which they were assumed" $
    map conditions (take 1 (dfs (from "if (a < 5) { } if (b < 6) { } if (a < 7) { }"))) `shouldBe` [[a <. 5, b <. 6, a <. 7]]
  it "a condition that's known to be true only goes left, and assumes nothing" $
    fmap conditions (from "x = 3; if (x < 5) { }") `shouldBe` Fork (Leaf []) Dead
  it "a condition that's known to be false only goes right" $
    fmap conditions (from "x = 7; if (x < 5) { }") `shouldBe` Fork Dead (Leaf [])
  it "a loop that counts to 3 has one path" $
    ends "i" (cutoff 50 (from "i = 0; while (i < 3) { i = i + 1; }")) `shouldBe` [Just (Lit 3)]
  it "an endless loop can be cut off, because every decision is a level" $
    length (dfs (cutoff 50 (from "while (0 == 0) { }"))) `shouldBe` 0
  it "a failed assert ends its path, and the other side goes on" $
    [(failed, readVar "x" (store end)) | (failed, end) <- dfs (from "x = 0; assert(a < 5); x = 1;")]
      `shouldBe` [(Nothing, Just (Lit 1)), (Just (a <. 5), Just (Lit 0))]
  it "a failed assert is given as it was written" $
    [c | (Just c, _) <- dfs (from "x = a + 1; assert(x < 5);")] `shouldBe` [Rel Lt (Var "x") (Lit 5)]
  it "a side is dropped if its conditions aren't possible" $
    fmap conditions (exploring (notElem (a <. 5)) "if (a < 5) { }") `shouldBe` Fork Dead (Leaf [Rel Le (Lit 5) (Var "a")])
  it "all conditions so far decide what's possible, in order" $
    map conditions (dfs (exploring (`elem` [[a <. 5], [a <. 5, b <. 6]]) "if (a < 5) { } if (b < 6) { }"))
      `shouldBe` [[a <. 5, b <. 6]]
  it "nothing below a dropped side is explored" $
    length (dfs (exploring (notElem (a <. 5)) "if (a < 5) { while (b < 6) { } }")) `shouldBe` 1
  it "every real run is one of the paths, with the same end" $ obeys isAPath
  where
    a = Var "a"
    b = Var "b"
    x <. n = Rel Lt x (Lit n)
    from = exploring (const True)
    exploring can text = case parseProgram text of
      Just p -> explore (body p) (World {store = unknowns ["a", "b"], assumed = [], possible = can})
      Nothing -> error ("the parser from 06/10 can't read this: " ++ text)
    ends name tree = [readVar name (store end) | (_, end) <- dfs tree]
    conditions (_, end) = assumed end
    obeys :: (Program -> Property) -> Expectation
    obeys = holds

    -- Go the way that a real run went. There, all conditions must be true for its inputs, and
    -- the formulas must give the values that it ended with.
    isAPath program = forAll ((,) <$> choose (0, 9) <*> choose (0, 9)) $ \(m, n) ->
      let given = [("a", m), ("b", n)]
          start = World {store = unknowns ["a", "b"], assumed = [], possible = const True}
       in case slowly 40 (body program) given of
            Nothing -> discard
            Just (made, real) -> case follow (map snd made) (explore (body program) start) of
              Nothing -> Left "this way isn't in the tree" === Right made
              Just (failed, end) ->
                Right (failed, filter ((/= Right True) . evalCond given) (assumed end), if failed == Nothing then values given end else [])
                  === (Right (broken real, [], either (const []) sort real) :: Either String (Maybe Cond, [Cond], [(String, Int)]))
    values given end = sort [(name, n) | (name, e) <- store end, Right n <- [evalExpr given e]]
    broken (Left (AssertFailed c)) = Just c
    broken _ = Nothing
    follow :: [Bool] -> Tree t -> Maybe t
    follow [] (Leaf t) = Just t
    follow (True : rest) (Fork left _) = follow rest left
    follow (False : rest) (Fork _ right) = follow rest right
    follow _ _ = Nothing
