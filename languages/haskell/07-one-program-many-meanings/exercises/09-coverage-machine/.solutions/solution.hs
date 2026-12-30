{-# LANGUAGE TypeFamilies #-}

module A07.Ex09CoverageMachine where

import A01.Ex10Store (Store, readVar, writeVar)
import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), Fault (..), RelOp (..), rel)
import A02.Ex09Statements (Program (..), Stmt (..))
import A04.Ex09NumbersOrRanges ()
import A07.Ex07Machine (Machine (..), exec)
import Control.Monad.Except (ExceptT, runExceptT, throwError)
import Control.Monad.State (State, execState, gets, modify)
import Data.List (nub)

-- | A condition, as it was written, and which way it went.
type Decision = (Cond, Bool)

-- | A program with a door that's hard to open.
vault :: Program
vault =
  Program
    ["key"]
    [ "open" := Lit 0,
      If
        (Rel Lt (Var "key") (Lit 100))
        [ If
            (Rel Eq (Arith Mul (Var "key") (Var "key")) (Arith Add (Arith Mul (Lit 7) (Var "key")) (Lit 1710)))
            ["open" := Lit 1]
            []
        ]
        []
    ]

-- | The variables, and the decisions so far. The newest is in front.
data World = World {store :: Store Int, seen :: [Decision]}

-- Here the state is underneath failure. When a program crashes, we still want to know how
-- it got there. The other order would lose exactly the runs we care about most.

type Covering = ExceptT Fault (State World)

instance Machine Covering where
  type Value Covering = Int
  getVar name = do
    found <- gets (readVar name . store)
    case found of
      Nothing -> throwError (Unbound name)
      Just n -> pure n
  setVar name n = modify (\world -> world {store = writeVar name n (store world)})
  branch c@(Rel op _ _) x y = do
    let answer = rel op x y
    modify (\world -> world {seen = (c, answer) : seen world})
    pure answer
  crash c = throwError (AssertFailed c)

coverage :: Program -> [Int] -> [Decision]
coverage program values = nub (reverse (seen end))
  where
    start = World {store = zip (inputs program) values, seen = []}
    end = execState (runExceptT (exec (body program) :: Covering ())) start

branches :: [Stmt] -> [Decision]
branches = nub . concatMap from
  where
    from statement = case statement of
      _ := _ -> []
      Assert c -> both c
      If c yes no -> both c ++ branches yes ++ branches no
      While c block -> both c ++ branches block
    both c = [(c, True), (c, False)]

missed :: Program -> [[Int]] -> [Decision]
missed program tries = filter (`notElem` taken) (branches (body program))
  where
    taken = concatMap (coverage program) tries

-- Found by trying every key below 100. With two inputs that would be 10,000 runs, and with
-- four it's hopeless. The capstone solves for the key instead.

vaultKey :: Int
vaultKey = 45
