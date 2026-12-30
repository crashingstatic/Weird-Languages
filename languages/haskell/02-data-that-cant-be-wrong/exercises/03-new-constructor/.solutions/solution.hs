module A02.Ex03NewConstructor where

type User = String

-- | Something that a server writes to its security log.
data Event
  = Login User
  | Logout User
  | Download User Int -- how many bytes
  | PasswordReset User
  deriving (Eq, Show)

-- | One line for a person to read.
describe :: Event -> String
describe (Login user) = user ++ " logged in"
describe (Logout user) = user ++ " logged out"
describe (Download user bytes) = user ++ " downloaded " ++ show bytes ++ " bytes"
describe (PasswordReset user) = user ++ " reset a password"

-- | Who did it?
actor :: Event -> User
actor (Login user) = user
actor (Logout user) = user
actor (Download user _) = user
actor (PasswordReset user) = user

-- | Did this event move any data, and how much?
bytesMoved :: Event -> Int
bytesMoved (Login _) = 0
bytesMoved (Logout _) = 0
bytesMoved (Download _ bytes) = bytes
bytesMoved (PasswordReset _) = 0

-- This one had a catch-all, `needsReview _ = False`. It answered for an event that
-- didn't exist when it was written, and GHC had nothing to warn about. With every event
-- listed, the next new constructor gets a warning here too.

-- | Should a person look at this event?
needsReview :: Event -> Bool
needsReview (Login _) = False
needsReview (Logout _) = False
needsReview (Download _ bytes) = bytes > 1_000_000
needsReview (PasswordReset _) = True
