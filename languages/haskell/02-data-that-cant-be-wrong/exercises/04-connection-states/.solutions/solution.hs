module A02.Ex04ConnectionStates where

-- The C struct could hold 2 * 2 * 2 combinations of "is it set?" for its flag and
-- pointers, and most of them were bugs. This type can only hold the four that make sense.

data Connection
  = Connecting Int -- which try this is
  | Open String -- the session ID
  | Failed String -- the reason
  | Closed
  deriving (Eq, Show)

-- | A new connection, on its first try.
start :: Connection
start = Connecting 1

-- | The server accepted us and gave us a session ID.
accepted :: String -> Connection -> Connection
accepted sessionId (Connecting _) = Open sessionId
accepted _ other = other -- a catch-all is fine here: it really means "every other state"

-- | The server didn't answer in time.
timedOut :: Connection -> Connection
timedOut (Connecting try)
  | try < 3 = Connecting (try + 1)
  | otherwise = Failed "no answer after 3 tries"
timedOut other = other

-- Nobody has to remember to clear the session ID here. `Closed` has no place to put one.

-- | We hang up.
close :: Connection -> Connection
close _ = Closed

-- | The session ID, if there is a live session.
session :: Connection -> Maybe String
session (Open sessionId) = Just sessionId
session _ = Nothing
