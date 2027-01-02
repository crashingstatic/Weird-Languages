module A07.Ex04StateTFromScratch where

import Control.Monad (ap, liftM)

-- | A step that has a state of type `s`, on top of steps of type `m`.
newtype StateT s m a = StateT {runStateT :: s -> m (a, s)}

instance Monad m => Functor (StateT s m) where
  fmap = liftM

instance Monad m => Applicative (StateT s m) where
  pure a = StateT (\s -> pure (a, s))
  (<*>) = ap

-- This is State from 06/04 with one change. Running the first step is now itself a step in
-- m, so we need m's own "and then" to get at the result. What failing or printing means is
-- up to m, and we never have to know.

instance Monad m => Monad (StateT s m) where
  StateT step >>= next = StateT go
    where
      go before = do
        (a, between) <- step before
        runStateT (next a) between

get :: Monad m => StateT s m s
get = StateT (\s -> pure (s, s))

put :: Monad m => s -> StateT s m ()
put new = StateT (\_ -> pure ((), new))

-- | Do a step from the level below. The state stays as it is.
lift :: Monad m => m a -> StateT s m a
lift inner = StateT go
  where
    go s = do
      a <- inner
      pure (a, s)
