module A02.Ex04ConnectionStates where

-- TASK: give each state the data that makes sense in it, and nothing more.
data Connection
  = Connecting
  | Open
  | Failed
  | Closed
  deriving (Eq, Show)

-- | A new connection, on its first try.
start :: Connection
start = _

-- | The server accepted us and gave us a session ID.
accepted :: String -> Connection -> Connection
accepted = _

-- | The server didn't answer in time.
timedOut :: Connection -> Connection
timedOut = _

-- | We hang up.
close :: Connection -> Connection
close = _

-- | The session ID, if there is a live session.
session :: Connection -> Maybe String
session = _
