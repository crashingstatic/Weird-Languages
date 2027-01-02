{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A04.Ex08Render (render)
import A05.Ex09RandomPrograms ()
import A06.Ex08ParserCore (runParser)
import A06.Ex10ParsePrograms
import LawKit
import Test.QuickCheck (Property, (===))
import TestKit

main :: IO ()
main = exercise $ do
  it "an assignment" $ one "a = a + 1;" `shouldBe` Just ("a" := plus1)
  it "an assert" $ one "assert(a < 9);" `shouldBe` Just (Assert small)
  it "an if without an else" $ one "if (a < 9) { a = a + 1; }" `shouldBe` Just (If small ["a" := plus1] [])
  it "an if with an else" $ one "if (a < 9) { } else { a = a + 1; }" `shouldBe` Just (If small [] ["a" := plus1])
  it "a while loop" $ one "while (a < 9) { a = a + 1; assert(a < 9); }" `shouldBe` Just (While small ["a" := plus1, Assert small])
  it "statement leaves what comes after it" $ fmap snd (runParser statement "a = 1; b = 2;") `shouldBe` Just "b = 2;"
  it "a name may start with a keyword" $ one "iffy = 1;" `shouldBe` Just ("iffy" := Lit 1)
  it "a program with inputs" $ parseProgram "input a, b; a = 1;" `shouldBe` Just (Program ["a", "b"] ["a" := Lit 1])
  it "a program without inputs" $ parseProgram "a = 1;" `shouldBe` Just (Program [] ["a" := Lit 1])
  it "an empty program" $ map parseProgram ["", " \n "] `shouldBe` [Just (Program [] []), Just (Program [] [])]
  it "spaces and line breaks don't matter" $
    map parseProgram ["input a;if(a<9){a=a+1;}else{a=1;}", "\n input a ;\n\n if ( a < 9 )\n{ a = a + 1 ; }\nelse\n{ a = 1 ; }\n"]
      `shouldBe` replicate 2 (Just (Program ["a"] [If small ["a" := plus1] ["a" := Lit 1]]))
  it "a missing part is an error" $
    [t | t <- ["a = 1", "a = ;", "input a a = 1;", "input ;", "if (a < 9) a = 1;", "if a < 9 { }", "while (a) { }", "assert a < 9;", "if (a < 9) { a = 1;"], accepted t]
      `shouldBe` []
  it "anything left at the end is an error" $ [t | t <- ["a = 1; }", "a = 1; b", "a = 1;;", "input a; input b;"], accepted t] `shouldBe` []
  it "a keyword can't be a variable" $ [t | t <- ["while = 1;", "a = else;", "input if;"], accepted t] `shouldBe` []
  it "reading any rendered program gives it back" $ obeys (\p -> parseProgram (render p) === Just p)
  where
    small = Rel Lt (Var "a") (Lit 9)
    plus1 = Arith Add (Var "a") (Lit 1)
    accepted text = parseProgram text /= Nothing
    obeys :: (Program -> Property) -> Expectation
    obeys = holds
    one text = case runParser statement text of
      Just (result, "") -> Just result
      _ -> Nothing
