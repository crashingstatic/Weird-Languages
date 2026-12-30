-- | For tests about what GHC accepts and rejects. You don't need to read it.
module CompileKit (compiles, isRejected) where

import Data.List (isInfixOf, isPrefixOf)
import System.Environment (getEnv)
import System.Exit (ExitCode (..))
import System.Process (readProcessWithExitCode)
import Test.Hspec (Expectation, expectationFailure)

-- | GHC must accept these lines as a module. Lines at the top that start with "{-#" turn on
-- extensions.
compiles :: [String] -> Expectation
compiles source = do
  result <- ghc source
  case result of
    Nothing -> pure ()
    Just message -> complain "This should compile, but GHC rejects it:" source message

-- | GHC must reject these lines with the given error code. Another error doesn't count,
-- because then the test would be wrong, or some other piece would be missing.
isRejected :: String -> [String] -> Expectation
isRejected code source = do
  result <- ghc source
  case result of
    Nothing -> complain "This compiles, and it shouldn't:" source ""
    Just message
      | code `isInfixOf` message -> pure ()
      | otherwise -> complain ("GHC should reject this with " ++ code ++ ", but it says something else:") source message

complain :: String -> [String] -> String -> Expectation
complain title source message = expectationFailure (unlines ([title, ""] ++ map ("    " ++) source ++ ["", message]))

-- | What GHC says about a module, or Nothing if it compiles.
ghc :: [String] -> IO (Maybe String)
ghc source = do
  path <- getEnv "COURSE_PATH"
  folder <- getEnv "COURSE_TEMP"
  let file = folder ++ "/Snippet.hs"
      flags = ["-v0", "-fno-code", "-XGHC2021", "-fdefer-typed-holes", "-w", "-i" ++ path]
      (extensions, code) = span ("{-#" `isPrefixOf`) source
  writeFile file (unlines (extensions ++ "module Snippet where" : code))
  (status, _, message) <- readProcessWithExitCode "ghc-9.10.3" (flags ++ [file]) ""
  pure (if status == ExitSuccess then Nothing else Just message)
