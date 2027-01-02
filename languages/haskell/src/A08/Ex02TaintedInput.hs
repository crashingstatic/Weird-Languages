-- The constructor of `Text` isn't in this list. Outside this module, the functions below
-- are the only way to get one.
module A08.Ex02TaintedInput (Raw, Safe, Text, fromUser, escape, findUser, forLog) where

-- | Text that came from outside.
data Raw

-- | Text that can't break out of its quotes.
data Safe

newtype Text trust = Text String

-- In three of these four types, the type variables are too loose. In one of them, `any` is
-- exactly right.

-- | Anything a user typed.
fromUser :: String -> Text any
fromUser = Text

-- | Make text safe for a query: every ' becomes ''.
escape :: Text any -> Text other
escape (Text text) = _

-- | The query that finds a user by name.
findUser :: Text any -> String
findUser (Text name) = "SELECT * FROM users WHERE name = '" ++ name ++ "'"

-- | The text as it is, for the log.
forLog :: Text any -> String
forLog (Text text) = _
