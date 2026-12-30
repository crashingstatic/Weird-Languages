{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A08.Ex08ConfirmedFindings
import CompileKit
import Data.Maybe (isJust)
import TestKit

main :: IO ()
main = exercise $ do
  it "inputs that break the assert are confirmed" $ confirmed copy [42, 23] fits `shouldBe` True
  it "inputs that don't aren't" $ confirmed copy [42, 22] fits `shouldBe` False
  it "inputs that never get to the assert aren't" $ confirmed copy [64, 23] fits `shouldBe` False
  it "breaking another assert doesn't count" $ confirmed twoAsserts [0] second `shouldBe` False
  it "but the right one does" $ (confirmed twoAsserts [0] first, confirmed twoAsserts [5] second) `shouldBe` (True, True)
  it "another kind of fault doesn't count" $
    confirmed (Program ["n"] ["m" := Var "z", Assert first]) [0] first `shouldBe` False
  it "the report" $
    fmap report (confirm (suspect copy [42, 23] fits)) `shouldBe` Just "Crash confirmed: len = 42, off = 23\n  assert(end <= 64) failed"
  it "GHC accepts a report of a confirmed finding" $ compiles (snippet ["x = fmap report (confirm candidate)"])
  it "GHC rejects a report of a candidate" $ isRejected "GHC-83865" (snippet ["x = report candidate"])
  it "GHC rejects a finding that's made by hand" $
    isRejected "GHC-01928" (snippet ["x = report (Finding program [1] c)"])
  it "GHC rejects a candidate that's turned into a confirmed finding with coerce" $
    isRejected "GHC-18872" ("import Data.Coerce" : snippet ["x = report (coerce candidate)"])
  where
    confirmed program values broken = isJust (confirm (suspect program values broken))
    snippet code =
      [ "import A02.Ex08Expressions",
        "import A02.Ex09Statements",
        "import A08.Ex08ConfirmedFindings",
        "c = Rel Lt (Var \"n\") (Lit 1)",
        "program = Program [\"n\"] [Assert c]",
        "candidate = suspect program [1] c"
      ]
        ++ code
    fits = Rel Le (Var "end") (Lit 64)
    small name = Rel Lt (Var name) (Lit 64)
    copy =
      Program
        ["len", "off"]
        [If (small "len") [If (small "off") ["end" := Arith Add (Var "off") (Var "len"), Assert fits] []] []]
    first = Rel Ne (Var "n") (Lit 0)
    second = Rel Ne (Var "n") (Lit 5)
    twoAsserts = Program ["n"] [Assert first, Assert second]
