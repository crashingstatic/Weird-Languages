module A02.Ex05ErrorsWithReasons where

import Text.Read (readMaybe)

-- | Settings as they arrive, for example from environment variables.
type Settings = [(String, String)]

data Config = Config {port :: Int, workers :: Int}
  deriving (Eq, Show)

data Problem
  = Missing String -- the setting's name
  | NotANumber String String -- the name, and the text we found
  | OutOfRange String Int -- the name, and the number we found
  deriving (Eq, Show)

-- The errors are part of the type, so a caller can see what might go wrong and handle
-- each one. An exception would do the same job, but nothing in the signature would say so.

-- `n` is compared with `low`, which is an `Int`. That's how `readMaybe` knows what to read:
-- GHC chooses by the type of the result. Aspect 04 is about that.

-- | Look up a setting that must be a whole number from `low` to `high`.
numberFrom :: Int -> Int -> String -> Settings -> Either Problem Int
numberFrom low high name settings = case lookup name settings of
  Nothing -> Left (Missing name)
  Just text -> case readMaybe text of
    Nothing -> Left (NotANumber name text)
    Just n
      | n < low || n > high -> Left (OutOfRange name n)
      | otherwise -> Right n

-- | A port from 1 to 65535, and from 1 to 64 workers.
readConfig :: Settings -> Either Problem Config
readConfig settings = case numberFrom 1 65535 "port" settings of
  Left problem -> Left problem
  Right p -> case numberFrom 1 64 "workers" settings of
    Left problem -> Left problem
    Right w -> Right Config {port = p, workers = w}
