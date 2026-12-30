module Main (main) where

import A07.Ex06LeastPrivilege
import CompileKit
import TestKit

main :: IO ()
main = exercise $ do
  it "the greeter knows your name" $ runPlugin greeter [("name", "ana")] `shouldBe` ((), ["hello ana"])
  it "or it doesn't" $ runPlugin greeter [("color", "red")] `shouldBe` ((), ["hello stranger"])
  it "a plugin can use its settings" $ fst (runPlugin (setting "color") [("name", "ana"), ("color", "red")]) `shouldBe` Just "red"
  it "what it says is kept in order" $ runPlugin (say "a" >> say "b" >> pure 'x') [] `shouldBe` ('x', ["a", "b"])
  it "GHC accepts a plugin that does what it may" $
    compiles (plugin "Maybe String" "say \"hi\" >> setting \"name\"")
  it "GHC rejects a plugin that reads a file" $
    isRejected "GHC-25897" (plugin "String" "readFile \"/etc/passwd\"")
  it "GHC rejects a plugin that does it after something harmless" $
    isRejected "GHC-25897" (plugin "()" "say \"hi\" >> writeFile \"notes.txt\" \"boo\"")
  it "the host can still run a plugin for real" $
    compiles ["import A07.Ex06LeastPrivilege", "main :: IO ()", "main = greeter"]
  where
    plugin result body = ["import A07.Ex06LeastPrivilege", "plugin :: Plugin (" ++ result ++ ")", "plugin = " ++ body]
