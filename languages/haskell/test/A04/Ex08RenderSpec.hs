module Main (main) where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A04.Ex08Render
import qualified Data.Map as Map
import TestKit

main :: IO ()
main = exercise $ do
  it "numbers and variables" $ map render [Lit 7, Var "len"] `shouldBe` ["7", "len"]
  it "negative numbers get parentheses" $ render (Arith Sub x (Lit (-3))) `shouldBe` "x - (-3)"
  it "one operator" $ [render (Arith op x y) | op <- [Add, Sub, Mul]] `shouldBe` ["x + y", "x - y", "x * y"]
  it "* inside + needs no parentheses" $
    (render (Arith Add x (Arith Mul y z)), render (Arith Add (Arith Mul x y) z)) `shouldBe` ("x + y * z", "x * y + z")
  it "+ inside * needs them" $
    (render (Arith Mul x (Arith Add y z)), render (Arith Mul (Arith Add x y) z)) `shouldBe` ("x * (y + z)", "(x + y) * z")
  it "the left side of the same level doesn't need them" $
    (render (Arith Sub (Arith Sub x y) z), render (Arith Mul (Arith Mul x y) z)) `shouldBe` ("x - y - z", "x * y * z")
  it "the right side of the same level does" $
    (render (Arith Sub x (Arith Sub y z)), render (Arith Add x (Arith Add y z))) `shouldBe` ("x - (y - z)", "x + (y + z)")
  it "two different expressions never look the same (2,703 expressions)" $
    take 1 [es | es <- Map.elems (Map.fromListWith (++) [(render e, [e]) | e <- expressions]), length es > 1]
      `shouldBe` []
  it "conditions" $
    [render (Rel op x (Lit 1)) | op <- [Lt, Le, Eq, Ne]] `shouldBe` ["x < 1", "x <= 1", "x == 1", "x != 1"]
  it "an assignment and an assert" $
    (render ("x" := Arith Add x (Lit 1)), render (Assert (Rel Ne x y))) `shouldBe` ("x = x + 1;", "assert(x != y);")
  it "a while loop" $
    lines (render (While (Rel Lt x y) ["x" := Arith Add x (Lit 1)])) `shouldBe` ["while (x < y) {", "  x = x + 1;", "}"]
  it "an if with an else" $
    lines (render (If (Rel Eq x y) ["x" := Lit 1] ["y" := Lit 2]))
      `shouldBe` ["if (x == y) {", "  x = 1;", "} else {", "  y = 2;", "}"]
  it "a program, with blocks inside blocks" $ lines (render overflow) `shouldBe` overflowText
  it "a program without inputs has no input line" $ render (Program [] ["x" := Lit 1]) `shouldBe` "x = 1;"
  where
    x = Var "x"
    y = Var "y"
    z = Var "z"
    atoms = [Lit 1, Lit (-2), x]
    combineAll es = [Arith op a b | op <- [Add, Sub, Mul], a <- es, b <- es]
    expressions = atoms ++ combineAll (atoms ++ combineAll atoms)
    overflow =
      Program
        ["len", "off"]
        [ If
            (Rel Lt (Var "len") (Lit 64))
            [ If
                (Rel Lt (Var "off") (Lit 64))
                ["end" := Arith Add (Var "off") (Var "len"), Assert (Rel Le (Var "end") (Lit 64))]
                []
            ]
            []
        ]
    overflowText =
      [ "input len, off;",
        "if (len < 64) {",
        "  if (off < 64) {",
        "    end = off + len;",
        "    assert(end <= 64);",
        "  }",
        "}"
      ]
