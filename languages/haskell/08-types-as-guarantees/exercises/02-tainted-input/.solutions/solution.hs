-- The constructor of `Text` isn't in this list. Outside this module, the functions below
-- are the only way to get one.
module A08.Ex02TaintedInput (Raw, Safe, Text, fromUser, escape, findUser, forLog) where

-- | Text that came from outside.
data Raw

-- | Text that can't break out of its quotes.
data Safe

newtype Text trust = Text String

-- There's one way in, which gives Raw, and one way to the database, which wants Safe. Only
-- `escape` goes from one to the other, so nobody can forget it.

-- | Anything a user typed.
fromUser :: String -> Text Raw
fromUser = Text

-- | Make text safe for a query: every ' becomes ''.
escape :: Text Raw -> Text Safe
escape (Text text) = Text (concatMap double text)
  where
    double '\'' = "''"
    double c = [c]

-- | The query that finds a user by name.
findUser :: Text Safe -> String
findUser (Text name) = "SELECT * FROM users WHERE name = '" ++ name ++ "'"

-- | The text as it is, for the log.
forLog :: Text any -> String
forLog (Text text) = text
