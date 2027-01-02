{-# LANGUAGE TypeFamilies #-}

module A07.Ex08OrdinaryMachine where

import A01.Ex10Store (Store, readVar, writeVar)
import A02.Ex08Expressions (Cond (..), Fault (..), rel)
import A02.Ex09Statements (Stmt (..))
import A04.Ex09NumbersOrRanges ()
import A07.Ex07Machine (Machine (..), exec)
import Control.Monad.State (StateT, execStateT, gets, lift, modify)

-- | Steps that have a store of numbers, and can stop with a fault.
type Ordinary = StateT (Store Int) (Either Fault)

-- Failure is underneath the state, so a fault ends the run and nothing after it happens.

instance Machine Ordinary where
  type Value Ordinary = Int
  getVar name = do
    found <- gets (readVar name)
    case found of
      Nothing -> lift (Left (Unbound name))
      Just n -> pure n
  setVar name n = modify (writeVar name n)
  branch (Rel op _ _) x y = pure (rel op x y)
  crash c = lift (Left (AssertFailed c))

-- The type picks the machine. The rest is exec.

runOrdinary :: [Stmt] -> Store Int -> Either Fault (Store Int)
runOrdinary statements = execStateT (exec statements :: Ordinary ())
