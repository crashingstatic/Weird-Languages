{-# LANGUAGE TypeFamilies #-}

module Capstone.M2Unknowns where

import A01.Ex10Store (Store, readVar, writeVar)
import A02.Ex08Expressions (Cond (..), Expr (..), opposite, rel)
import A02.Ex09Statements (Stmt)
import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex10Unknowns ()
import A06.Ex07SearchAnyOrder ()
import A07.Ex07Machine (Machine (..), exec)
import Control.Monad.Except (ExceptT, runExceptT, throwError)
import Control.Monad.State (StateT, get, gets, lift, modify, put, runStateT)
import Data.Maybe (fromMaybe)

-- | How far one path through a program has got.
data World = World
  { -- | What each variable holds, as a formula of the inputs.
    store :: Store Expr,
    -- | What must be true of the inputs to get here, in order.
    assumed :: [Cond],
    -- | Can these conditions all be true together? If not, the path is dropped. Milestone 5
    -- gives a real answer. Until then it's always yes.
    possible :: [Cond] -> Bool
  }

-- | Steps that can go several ways, that have a world, and that can stop at a failed assert.
type Symbolic = ExceptT Cond (StateT World Tree)

instance Machine Symbolic where
  type Value Symbolic = Expr
  getVar name = gets (fromMaybe (Var name) . readVar name . store)
  setVar name value = modify (\world -> world {store = writeVar name value (store world)})

  -- From here on there are two worlds. Neither can disturb the other, because a world is a
  -- value. Nothing is saved, copied or put back.
  branch (Rel op _ _) x y = do
    answer <- choose (Fork (Leaf True) (Leaf False))
    world <- get
    let side = if answer then Rel op x y else opposite (Rel op x y)
        conditions = assumed world ++ [side]
    case side of
      -- Two numbers. Only one side can be true, and there's nothing to assume.
      Rel op' (Lit m) (Lit n)
        | rel op' m n -> pure answer
        | otherwise -> choose Dead
      _
        | possible world conditions -> answer <$ put world {assumed = conditions}
        | otherwise -> choose Dead
    where
      choose = lift . lift
  crash = throwError

-- `exec` is the one from aspect 07. It still thinks that it runs a program once.

-- | Every way that these statements can go, from this world. Each gives the assert that
-- failed, if one did, and the world at the end.
explore :: [Stmt] -> World -> Tree (Maybe Cond, World)
explore statements world = fmap ending (runStateT (runExceptT (exec statements :: Symbolic ())) world)
  where
    ending (Left c, end) = (Just c, end)
    ending (Right (), end) = (Nothing, end)
