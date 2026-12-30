module A07.Ex06LeastPrivilege where

import Control.Monad.State (State, get, put, runState)
import System.Environment (lookupEnv)

-- | Everything that a plugin is meant to do.
class Monad m => Allowed m where
  -- | The value of a setting, if it's there.
  setting :: String -> m (Maybe String)

  -- | Show a line to the user.
  say :: String -> m ()

-- | In the real program, settings are environment variables.
instance Allowed IO where
  setting = lookupEnv
  say = putStrLn

-- | A plugin that gives an `a`. This type is too generous: something of type `IO a` can
-- also delete your files. Change it, so that a plugin can use `Allowed` and nothing else.
type Plugin a = IO a

-- | Say "hello <name>", with the setting "name", or "hello stranger" if there isn't one.
greeter :: Plugin ()
greeter = _

-- | Run a plugin without any I/O, with these settings. Gives its result, and what it said.
runPlugin :: Plugin a -> [(String, String)] -> (a, [String])
runPlugin plugin settings = _
