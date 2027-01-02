module A07.Ex04StateTFromScratch where

import Control.Monad (ap, liftM)

-- | A step that has a state of type `s`, on top of steps of type `m`.
newtype StateT s m a = StateT {runStateT :: s -> m (a, s)}

instance Monad m => Functor (StateT s m) where
  fmap = liftM

instance Monad m => Applicative (StateT s m) where
  pure a = _
  (<*>) = ap

instance Monad m => Monad (StateT s m) where
  StateT step >>= next = _

get :: Monad m => StateT s m s
get = _

put :: Monad m => s -> StateT s m ()
put new = _

-- | Do a step from the level below. The state stays as it is.
lift :: Monad m => m a -> StateT s m a
lift inner = _
