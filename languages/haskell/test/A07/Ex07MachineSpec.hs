{-# LANGUAGE TypeFamilies #-}

module Main (main) where

import A01.Ex10Store (Store, readVar, writeVar)
import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..), rel)
import A02.Ex09Statements (Stmt (..))
import A03.Ex10Bisect (Interval (..))
import A07.Ex07Machine
import Control.Monad.State (State, execState, gets, modify, state)
import TestKit

-- | A machine on numbers that writes down everything it's asked to do.
newtype Diary a = Diary (State ([String], Store Int) a)
  deriving (Functor, Applicative, Monad)

write :: String -> Diary ()
write line = Diary (modify (\(ls, store) -> (ls ++ [line], store)))

instance Machine Diary where
  type Value Diary = Int
  getVar name = write ("get " ++ name) >> Diary (gets (maybe 0 id . readVar name . snd))
  setVar name n = write ("set " ++ name ++ " " ++ show n) >> Diary (modify (fmap (writeVar name n)))
  branch (Rel op _ _) x y = write (unwords ["is", show x, show op, show y]) >> pure (rel op x y)
  crash (Rel op _ _) = write ("crash " ++ show op)

diary :: [Stmt] -> [String]
diary statements = fst (execState action ([], [("a", 2)]))
  where
    Diary action = exec statements

-- | A machine on ranges. Its branches go wherever a script says.
newtype Scripted a = Scripted (State ([Bool], Store Interval) a)
  deriving (Functor, Applicative, Monad)

instance Machine Scripted where
  type Value Scripted = Interval
  getVar name = Scripted (gets (maybe (Interval 0 9) id . readVar name . snd))
  setVar name range = Scripted (modify (fmap (writeVar name range)))
  branch _ _ _ = Scripted (state (\(script, store) -> (take 1 script == [True], (drop 1 script, store))))
  crash _ = pure ()

main :: IO ()
main = exercise $ do
  it "an assignment evaluates, then writes" $ diary ["b" := Arith Add a (Lit 3)] `shouldBe` ["get a", "set b 5"]
  it "both sides are evaluated, from left to right" $ diary ["b" := Arith Sub (Var "x") (Var "y")] `shouldBe` ["get x", "get y", "set b 0"]
  it "statements run in order, and see earlier writes" $
    diary ["b" := Lit 7, "a" := Var "b"] `shouldBe` ["set b 7", "get b", "set a 7"]
  it "an if asks the machine, and runs one side" $
    (diary [If (Rel Lt a (Lit 5)) ["b" := Lit 1] ["b" := Lit 2]], diary [If (Rel Lt (Lit 5) a) ["b" := Lit 1] ["b" := Lit 2]])
      `shouldBe` (["get a", "is 2 Lt 5", "set b 1"], ["get a", "is 5 Lt 2", "set b 2"])
  it "a while asks again after each round" $
    diary [While (Rel Lt a (Lit 4)) ["a" := Arith Add a (Lit 1)], "b" := Lit 0]
      `shouldBe` ["get a", "is 2 Lt 4", "get a", "set a 3", "get a", "is 3 Lt 4", "get a", "set a 4", "get a", "is 4 Lt 4", "set b 0"]
  it "an assert that holds does nothing more" $ diary [Assert (Rel Eq a (Lit 2))] `shouldBe` ["get a", "is 2 Eq 2"]
  it "an assert that fails crashes" $ diary [Assert (Rel Ne a (Lit 2))] `shouldBe` ["get a", "is 2 Ne 2", "crash Ne"]
  it "if crash comes back, the program goes on" $ last (diary [Assert (Rel Ne a (Lit 2)), "b" := Lit 1]) `shouldBe` "set b 1"
  it "the same exec runs on ranges" $
    ranges [] ["b" := Arith Mul a (Lit 10), "c" := Arith Sub (Var "b") a]
      `shouldBe` [Just (Interval 0 90), Just (Interval (-9) 90)]
  it "the machine decides which way to go, not exec" $
    ranges [True, True, False] ["b" := Lit 0, While (Rel Lt (Lit 1) (Lit 0)) ["b" := Arith Add (Var "b") (Lit 1)]]
      `shouldBe` [Just (Interval 2 2), Nothing]
  where
    a = Var "a"
    ranges script statements = map (`readVar` snd (execState action (script, []))) ["b", "c"]
      where
        Scripted action = exec statements
