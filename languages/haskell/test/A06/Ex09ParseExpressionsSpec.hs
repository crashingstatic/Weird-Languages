{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..))
import A04.Ex08Render (render)
import A05.Ex09RandomPrograms (conds)
import A06.Ex08ParserCore (Parser, number, runParser, symbol)
import A06.Ex09ParseExpressions
import LawKit
import Test.QuickCheck (Property, forAll, (===))
import TestKit

main :: IO ()
main = exercise $ do
  it "numbers and variables" $ map whole ["42", "len"] `shouldBe` [Just (Lit 42), Just (Var "len")]
  it "one operator" $
    map whole ["a + b", "a - b", "a * b"] `shouldBe` [Just (Arith op a b) | op <- [Add, Sub, Mul]]
  it "- groups from the left" $ whole "a - b - 1" `shouldBe` Just (Arith Sub (Arith Sub a b) (Lit 1))
  it "* comes before + and -" $
    map whole ["a + b * 2", "a * b - 2"] `shouldBe` [Just (Arith Add a (Arith Mul b (Lit 2))), Just (Arith Sub (Arith Mul a b) (Lit 2))]
  it "parentheses come first" $
    map whole ["a * (b + 2)", "a - (b - 1)"] `shouldBe` [Just (Arith Mul a (Arith Add b (Lit 2))), Just (Arith Sub a (Arith Sub b (Lit 1)))]
  it "negative numbers in parentheses" $
    map whole ["(-3)", "a - (-3)", "( - 3 )"] `shouldBe` [Just (Lit (-3)), Just (Arith Sub a (Lit (-3))), Just (Lit (-3))]
  it "spaces don't matter" $ map whole ["a+b*2", "a  +\n b *  2"] `shouldBe` replicate 2 (Just (Arith Add a (Arith Mul b (Lit 2))))
  it "50 pairs of parentheses" $ whole (replicate 50 '(' ++ "a" ++ replicate 50 ')') `shouldBe` Just a
  it "text that isn't an expression" $ map whole ["", "+", "a +", "(a", "a b", "* a", "-3", "if"] `shouldBe` replicate 8 Nothing
  it "chainLeft works for other things too" $
    fmap fst (runParser (chainLeft number ((-) <$ symbol "-")) "10 - 3 - 2") `shouldBe` Just 5
  it "every comparison" $
    map (all' condition) ["a < b", "a <= b", "a == b", "a != b"] `shouldBe` [Just (Rel op a b) | op <- [Lt, Le, Eq, Ne]]
  it "a condition compares whole expressions" $
    all' condition "a + 1 <= b * 2" `shouldBe` Just (Rel Le (Arith Add a (Lit 1)) (Arith Mul b (Lit 2)))
  it "reading a rendered expression gives it back" $ obeys (\e -> whole (render e) === Just e)
  it "reading a rendered condition gives it back" $
    holds (forAll (conds ["a", "b"]) (\c -> all' condition (render c) === Just c))
  where
    a = Var "a"
    b = Var "b"
    whole = all' expression
    obeys :: (Expr -> Property) -> Expectation
    obeys = holds

    -- The result, if the parser reads everything.
    all' :: Parser a -> String -> Maybe a
    all' parser text = case runParser parser text of
      Just (result, "") -> Just result
      _ -> Nothing
