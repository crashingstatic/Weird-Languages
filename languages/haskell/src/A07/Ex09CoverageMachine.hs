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

-- TASK: write a machine that remembers its decisions, and these. PROBLEM.md says more.
--   coverage   the decisions that a program makes for some inputs
--   branches   every decision that a program could make
--   missed     the branches that none of these inputs take
--   vaultKey   an input that opens the vault
