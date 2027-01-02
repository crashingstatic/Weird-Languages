module A02.Ex03NewConstructor where

type User = String

-- | Something that a server writes to its security log.
data Event
  = Login User
  | Logout User
  | Download User Int -- how many bytes
  | PasswordReset User -- TASK: this one is new. No function below handles it yet.
  deriving (Eq, Show)

-- | One line for a person to read.
describe :: Event -> String
describe (Login user) = user ++ " logged in"
describe (Logout user) = user ++ " logged out"
describe (Download user bytes) = user ++ " downloaded " ++ show bytes ++ " bytes"

-- | Who did it?
actor :: Event -> User
actor (Login user) = user
actor (Logout user) = user
actor (Download user _) = user

-- | Did this event move any data, and how much?
bytesMoved :: Event -> Int
bytesMoved (Login _) = 0
bytesMoved (Logout _) = 0
bytesMoved (Download _ bytes) = bytes

-- | Should a person look at this event?
needsReview :: Event -> Bool
needsReview (Download _ bytes) = bytes > 1_000_000
needsReview _ = False
