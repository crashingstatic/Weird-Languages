module Main (main) where

import A03.Ex09TreeOfChoices (Tree (..))
import A06.Ex04StateFromScratch
import TestKit

main :: IO ()
main = exercise $ do
  it "pure gives its value and leaves the state alone" $ runState (pure 'x') 5 `shouldBe` ('x', 5 :: Int)
  it "get gives the state and leaves it alone" $ runState get 5 `shouldBe` (5, 5 :: Int)
  it "put replaces the state" $ runState (put 9) 5 `shouldBe` ((), 9 :: Int)
  it ">>= passes the result to the next step" $ runState (pure 3 >>= \n -> pure (n * 2)) 'k' `shouldBe` (6 :: Int, 'k')
  it ">>= passes the changed state to the next step" $ runState (put 9 >>= \_ -> get) 5 `shouldBe` (9, 9 :: Int)
  it ">>= keeps what the last step did to the state" $ runState (get >>= \n -> put (n + 1)) 5 `shouldBe` ((), 6 :: Int)
  it "do works on your type" $ runState (do a <- tick; b <- tick; c <- tick; pure [a, b, c]) 10 `shouldBe` ([10, 11, 12], 13)
  it "the same steps can start from another state" $ map (fst . runState (tick >> tick)) [0, 50] `shouldBe` [1, 51]
  it "numbered counts from left to right" $
    runState (numbered (Fork (Fork (Leaf 'a') (Leaf 'b')) (Leaf 'c'))) 1
      `shouldBe` (Fork (Fork (Leaf (1, 'a')) (Leaf (2, 'b'))) (Leaf (3, 'c')), 4)
  it "numbered keeps dead ends and doesn't count them" $
    runState (numbered (Fork Dead (Fork (Leaf 'a') Dead))) 7 `shouldBe` (Fork Dead (Fork (Leaf (7, 'a')) Dead), 8)
  it "two trees in a row don't share numbers" $
    fst (runState (do a <- numbered (Fork (Leaf 'a') (Leaf 'b')); b <- numbered (Leaf 'c'); pure (a, b)) 1)
      `shouldBe` (Fork (Leaf (1, 'a')) (Leaf (2, 'b')), Leaf (3, 'c'))
  where
    tick = get >>= \n -> put (n + 1) >> pure n :: State Int Int
