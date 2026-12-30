module Main (main) where

import A07.Ex01StackTwoEffects
import Control.Monad.State (runStateT)
import TestKit

main :: IO ()
main = exercise $ do
  it "push puts a number on top" $ runStateT (push 5) [1, 2] `shouldBe` Right ((), [5, 1, 2])
  it "pop takes the top number off" $ runStateT pop [5, 1, 2] `shouldBe` Right (5, [1, 2])
  it "pop stops when the stack is empty" $ runStateT pop [] `shouldBe` Left "the stack is empty"
  it "one number" $ calculate "42" `shouldBe` Right 42
  it "each operator, with its numbers in order" $
    map calculate ["7 2 +", "7 2 -", "7 2 *", "7 2 /"] `shouldBe` [Right 9, Right 5, Right 14, Right 3]
  it "several operators" $ calculate "2 3 + 4 *" `shouldBe` Right 20
  it "a long one" $ calculate "5 1 2 + 4 * + 3 -" `shouldBe` Right 14
  it "too few numbers" $ calculate "1 +" `shouldBe` Left "the stack is empty"
  it "division by zero" $ calculate "1 0 / 5 +" `shouldBe` Left "division by zero"
  it "a word it doesn't know" $ calculate "1 2 plus" `shouldBe` Left "I don't know plus"
  it "the first problem is the one you get" $ calculate "+ oops" `shouldBe` Left "the stack is empty"
