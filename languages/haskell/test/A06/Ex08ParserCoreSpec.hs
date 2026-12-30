{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A06.Ex08ParserCore
import Control.Applicative (empty, many, some, (<|>))
import TestKit

main :: IO ()
main = exercise $ do
  it "pure reads nothing" $ runParser (pure 'x') "abc" `shouldBe` Just ('x', "abc")
  it "satisfy reads one character" $ map (runParser vowel) ["abc", "xyz", ""] `shouldBe` [Just ('a', "bc"), Nothing, Nothing]
  it ">>= goes on with the text that's left" $
    runParser (vowel >>= \a -> vowel >>= \b -> pure [b, a]) "aeb" `shouldBe` Just ("ea", "b")
  it ">>= fails if either step does" $ map (runParser (vowel >>= const vowel)) ["ab", "ba"] `shouldBe` [Nothing, Nothing]
  it "empty always fails" $ runParser (empty :: Parser Char) "abc" `shouldBe` Nothing
  it "<|> tries the second only if the first fails" $
    map (runParser (exactly "ab" <|> exactly "a")) ["abc", "acc", "ccc"] `shouldBe` [Just ("ab", "c"), Just ("a", "cc"), Nothing]
  it "after a failure, <|> starts again from the same place" $
    runParser (exactly "aab" <|> exactly "aac") "aacd" `shouldBe` Just ("aac", "d")
  it "you get many and some for free" $
    (runParser (many vowel) "xy", runParser (many vowel) "aexy", runParser (some vowel) "xy") `shouldBe` (Just ("", "xy"), Just ("ae", "xy"), Nothing)
  it "token skips the spaces after, not before" $
    (runParser (token vowel) "a \n\t b", runParser (token vowel) " a") `shouldBe` (Just ('a', "b"), Nothing)
  it "symbol reads exactly its text, and spaces" $
    (runParser (symbol "<=") "<=  1", runParser (symbol "<=") "< 1") `shouldBe` (Just ("<=", "1"), Nothing)
  it "number reads all the digits" $
    (runParser number "120 x", runParser number "7;", runParser number "x") `shouldBe` (Just (120, "x"), Just (7, ";"), Nothing)
  it "word reads letters and digits, and starts with a letter" $
    (runParser word "x1 = 2", runParser word "1x") `shouldBe` (Just ("x1", "= 2"), Nothing)
  it "keyword reads exactly that word" $
    (runParser (keyword "if") "if (a", runParser (keyword "if") "while") `shouldBe` (Just ((), "(a"), Nothing)
  it "keyword doesn't take the start of a longer word" $ runParser (keyword "if") "iffy = 1" `shouldBe` Nothing
  it "name reads any word that isn't reserved" $
    (map (runParser name) ["len < 64", "iffy", "input1"], map (runParser name) ["if (", "input a", "assert"])
      `shouldBe` ([Just ("len", "< 64"), Just ("iffy", ""), Just ("input1", "")], [Nothing, Nothing, Nothing])
  where
    vowel = satisfy (`elem` "aeiou")
    exactly = traverse (\c -> satisfy (== c))
