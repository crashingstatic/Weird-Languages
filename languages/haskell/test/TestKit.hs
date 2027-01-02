-- | The small test helper that every exercise uses. You don't need to read it.
module TestKit (exercise, it, shouldBe, Expectation, expectationFailure) where

import Control.Exception (AllocationLimitExceeded (..), AsyncException (StackOverflow), BlockedIndefinitelyOnMVar (..), BlockedIndefinitelyOnSTM (..), SomeException, TypeError (..), finally, fromException)
import Control.Monad (foldM_, forM_)
import Data.List (intercalate)
import Data.Maybe (isJust)
import GHC.Conc (disableAllocationLimit, enableAllocationLimit, setAllocationCounter)
import System.Environment (lookupEnv)
import System.Timeout (timeout)
import Test.Hspec hiding (shouldBe)
import Test.Hspec.Core.Formatters.V2
import Test.Hspec.Core.Runner (Config (..), defaultConfig, hspecWith)
import Test.Hspec.Core.Util (formatException)

-- | Run the tests, giving each one 10 seconds and 4 GB. Without the second limit, a loop that
-- collects an endless list fills the computer's memory before its time is up. The 4 GB count all
-- the data that a test makes, also what it has thrown away again. The reference solutions need
-- up to 1.2 GB. Course authors can set STOP_EARLY to stop at the first failure.
exercise :: Spec -> IO ()
exercise spec = do
  stopEarly <- isJust <$> lookupEnv "STOP_EARLY"
  let config = defaultConfig {configFormat = Just (formatterToFormat report), configFailFast = stopEarly}
  hspecWith config (around_ limited spec)
  where
    limited test = do
      setAllocationCounter 4_000_000_000
      enableAllocationLimit
      result <- timeout 10_000_000 test `finally` disableAllocationLimit
      maybe (expectationFailure "stopped after 10 seconds, so this probably never finishes") pure result

infix 1 `shouldBe`

-- | Like hspec's, but shows only the start of a long (or endless) value.
shouldBe :: (HasCallStack, Eq a, Show a) => a -> a -> Expectation
actual `shouldBe` expected
  | actual == expected = pure ()
  | otherwise = expectationFailure ("expected: " ++ start expected ++ "\n but got: " ++ start actual)
  where
    start x = case splitAt 200 (show x) of
      (shown, "") -> shown
      (shown, _) -> shown ++ "..."

-- | hspec's usual report, without the lines about random seeds and re-running. A problem
-- that breaks several tests is explained once.
report :: Formatter
report = checks {formatterDone = getFailMessages >>= foldM_ failure [] >> summary}
  where
    failure explained record = do
      let (groups, name) = failureRecordPath record
          title = intercalate ", " (groups ++ [name])
          problem = reason (failureRecordMessage record)
          text = maybe problem ("the same problem as: " ++) (lookup problem explained)
      writeLine ""
      withFailColor (writeLine title)
      forM_ (lines text) (writeLine . ("  " ++))
      pure (explained ++ [(problem, title)])
    summary = do
      total <- getTotalCount
      failed <- getFailCount
      writeLine ""
      if failed == 0
        then withSuccessColor (writeLine ("All " ++ show total ++ " tests pass."))
        else withFailColor (writeLine (show failed ++ " of " ++ show total ++ " tests fail."))

reason :: FailureReason -> String
reason NoReason = "failed"
reason (Reason message) = message
reason (ColorizedReason message) = message
reason (ExpectedButGot _ expected actual) = "expected: " ++ expected ++ "\n but got: " ++ actual
reason (Error _ problem) = explain problem

explain :: SomeException -> String
explain problem
  | Just StackOverflow <- fromException problem = "ran out of stack. Either this recursion never reaches its end, or too much unfinished work piled up"
  | Just AllocationLimitExceeded <- fromException problem = "stopped after making 4 GB of data, so this probably never finishes"
  | Just BlockedIndefinitelyOnSTM <- fromException problem = deadlock
  | Just BlockedIndefinitelyOnMVar <- fromException problem = deadlock
  | Just (TypeError message) <- fromException problem = message
  | otherwise = formatException problem
  where
    deadlock = "deadlock: this waits for something that can't happen anymore"
