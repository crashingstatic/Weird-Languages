module Main (main) where

import A08.Ex02TaintedInput
import CompileKit
import TestKit

main :: IO ()
main = exercise $ do
  it "escape doubles each quote" $ forLog (escape (fromUser "O'Brien")) `shouldBe` "O''Brien"
  it "escape leaves the rest alone" $ forLog (escape (fromUser "ana \"x\" \\ 1")) `shouldBe` "ana \"x\" \\ 1"
  it "an attack stays inside its quotes" $
    findUser (escape (fromUser "x' OR '1'='1")) `shouldBe` "SELECT * FROM users WHERE name = 'x'' OR ''1''=''1'"
  it "forLog shows what the user typed" $ forLog (fromUser "O'Brien") `shouldBe` "O'Brien"
  it "GHC accepts a query with escaped text" $ compiles (snippet "findUser (escape (fromUser \"ana\"))")
  it "GHC rejects a query with text straight from the user" $
    isRejected "GHC-83865" (snippet "findUser (fromUser \"ana\")")
  it "GHC rejects escaping twice" $ isRejected "GHC-83865" (snippet "escape (escape (fromUser \"ana\"))")
  it "GHC accepts both kinds for the log" $
    compiles (snippet "forLog (fromUser \"ana\") ++ forLog (escape (fromUser \"ana\"))")
  where
    snippet code = ["import A08.Ex02TaintedInput", "x = " ++ code]
