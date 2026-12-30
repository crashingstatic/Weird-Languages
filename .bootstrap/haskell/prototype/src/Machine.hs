{-# LANGUAGE TypeFamilies #-}
-- | Aspect 07. One interpreter; the monad decides what running means.
module Machine where

import Control.Monad
import Control.Monad.State
import Data.Kind (Type)
import Domain
import Store
import Syntax

class (Monad m, Domain (Value m)) => Machine m where
  type Value m :: Type
  getVar :: Name -> m (Value m)
  setVar :: Name -> Value m -> m ()
  branch :: RelOp -> Value m -> Value m -> m Bool
  crash :: Cond -> m ()

evalM :: Machine m => Expr -> m (Value m)
evalM (Lit n) = pure (lit n)
evalM (Var x) = getVar x
evalM (Arith op a b) = op2 op <$> evalM a <*> evalM b

exec :: Machine m => [Stmt] -> m ()
exec = mapM_ step where
  step (x := e) = evalM e >>= setVar x
  step (If c t e) = decide c >>= \b -> exec (if b then t else e)
  step w@(While c b) = decide c >>= \go -> when go (exec b >> step w)
  step (Assert c) = decide c >>= \ok -> unless ok (crash c)
  decide (Rel op a b) = join (branch op <$> evalM a <*> evalM b)

-- | Exercise 08: the ordinary meaning.
type Concrete = StateT (Store Int) (Either Fault)
instance Machine (StateT (Store Int) (Either Fault)) where
  type Value (StateT (Store Int) (Either Fault)) = Int
  getVar x = gets (readVar x) >>= maybe (lift (Left (Unbound x))) pure
  setVar x v = modify (writeVar x v)
  branch op a b = pure (rel op a b)
  crash c = lift (Left (AssertFailed c))
