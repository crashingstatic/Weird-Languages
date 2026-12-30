module A07.Ex03OrderMatters where

import Control.Monad (when)
import Control.Monad.Except (ExceptT, MonadError (..), runExceptT)
import Control.Monad.State (MonadState (..), State, StateT, modify, runState, runStateT)

-- Two programs. Their types say what they need: a state, and a way to fail. They don't say
-- how those two are combined.

-- | Count the attempt, then check the password. Three attempts are allowed.
login :: (MonadState Int m, MonadError String m) => String -> m ()
login password = do
  modify (+ 1)
  attempts <- get
  when (attempts > 3) (throwError "locked")
  when (password /= "swordfish") (throwError "wrong password")

-- | Move money from the first account to the second. It adds before it checks.
transfer :: (MonadState (Int, Int) m, MonadError String m) => Int -> m ()
transfer amount = do
  modify (\(from, to) -> (from, to + amount))
  (from, to) <- get
  when (from < amount) (throwError "not enough money")
  put (from - amount, to)

-- | Do something, and go on even if it fails.
try :: MonadError String m => m a -> m (Either String a)
try action = fmap Right action `catchError` (pure . Left)

-- | Failure is underneath the state. A step that fails has no state to give, so whoever
-- catches the failure goes on with the state from before the step.
undoing :: StateT s (Either String) a -> s -> (Either String a, s)
undoing action start = case runStateT _ start of
  Left problem -> (Left problem, start)
  Right (a, end) -> _

-- | The state is underneath failure. It's always there, whether or not a step failed.
keeping :: ExceptT String (State s) a -> s -> (Either String a, s)
keeping action start = runState _ start

-- The next two functions compile, and both have a serious bug. No blanks this time.

-- | Try these passwords, one after the other.
logins :: [String] -> [Either String ()]
logins passwords = concat (fst (undoing (traverse (try . login) passwords) 0))

-- | Make these transfers, and skip the ones that fail.
transfers :: [Int] -> (Int, Int) -> (Int, Int)
transfers amounts accounts = snd (keeping (traverse (try . transfer) amounts) accounts)
