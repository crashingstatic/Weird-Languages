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
  pure a = _
  (<*>) = ap

-- | Do the first step, then the next one, with the state that the first one left.
instance Monad (State s) where
  State step >>= next = _

-- | Give the state, and don't change it.
get :: State s s
get = _

-- | Replace the state.
put :: s -> State s ()
put new = _

-- | Give every leaf a number, from left to right. The state is the next number.
numbered :: Tree a -> State Int (Tree (Int, a))
numbered = _
