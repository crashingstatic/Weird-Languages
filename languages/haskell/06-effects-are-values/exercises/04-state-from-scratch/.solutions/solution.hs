module A06.Ex04StateFromScratch where

import A03.Ex09TreeOfChoices (Tree (..))
import Control.Monad (ap, liftM)

-- | A step that can read and change a state of type `s`, and gives an `a`. It's a function
-- from the state before to the result and the state after.
newtype State s a = State {runState :: s -> (a, s)}

-- | Every Monad must be a Functor and an Applicative too. These two lines are the same for
-- any Monad, because >>= and pure are enough to work them out.
instance Functor (State s) where
  fmap = liftM

instance Applicative (State s) where
  pure a = State (\s -> (a, s))
  (<*>) = ap

-- Nothing is modified. Each step gets a state and hands on another one, and >>= does the
-- handing on, so that nobody else has to.

-- | Do the first step, then the next one, with the state that the first one left.
instance Monad (State s) where
  State step >>= next = State go
    where
      go before = runState (next a) between
        where
          (a, between) = step before

-- | Give the state, and don't change it.
get :: State s s
get = State (\s -> (s, s))

-- | Replace the state.
put :: s -> State s ()
put new = State (const ((), new))

-- | Give every leaf a number, from left to right. The state is the next number.
numbered :: Tree a -> State Int (Tree (Int, a))
numbered (Leaf a) = do
  n <- get
  put (n + 1)
  pure (Leaf (n, a))
numbered (Fork left right) = do
  left' <- numbered left
  right' <- numbered right
  pure (Fork left' right')
numbered Dead = pure Dead
