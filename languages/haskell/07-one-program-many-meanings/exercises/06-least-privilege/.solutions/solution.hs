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

-- A plugin has to work for every m that is Allowed. It doesn't know which one it gets, so
-- the only steps it can use are the ones that they all have. The host picks the m.

-- | A plugin that gives an `a`. It can use what's in `Allowed`, and nothing else.
type Plugin a = forall m. Allowed m => m a

-- | Say "hello <name>", with the setting "name", or "hello stranger" if there isn't one.
greeter :: Plugin ()
greeter = do
  name <- setting "name"
  say ("hello " ++ maybe "stranger" id name)

-- | The settings, and what's been said so far.
newtype Sandbox a = Sandbox (State ([(String, String)], [String]) a)
  deriving (Functor, Applicative, Monad)

instance Allowed Sandbox where
  setting name = Sandbox $ do
    (settings, _) <- get
    pure (lookup name settings)
  say line = Sandbox $ do
    (settings, said) <- get
    put (settings, said ++ [line])

-- | Run a plugin without any I/O, with these settings. Gives its result, and what it said.
runPlugin :: Plugin a -> [(String, String)] -> (a, [String])
runPlugin plugin settings = case plugin of
  Sandbox action -> case runState action (settings, []) of
    (result, (_, said)) -> (result, said)
