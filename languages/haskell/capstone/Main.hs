-- | The finished tool: ./check --run FILE. It's complete. Your milestones do the work.
module Main (main) where

import A03.Ex10Bisect (Interval (..))
import A08.Ex08ConfirmedFindings (report)
import Capstone.M1Load (Problem (..), load)
import Capstone.M8Parallel (findCrashesWith)
import Control.Concurrent (setNumCapabilities)
import GHC.Conc (getNumProcessors)
import System.Environment (getArgs)
import System.Exit (die)

-- | Each input is a byte, and a path can have this many decisions.
range :: Interval
range = Interval 0 255

depth :: Int
depth = 150

main :: IO ()
main = do
  files <- getArgs
  text <- concat <$> traverse readFile files
  case load text of
    Left NotAProgram -> die "This isn't a program. Something doesn't fit the grammar in 06/10."
    Left (Unassigned name) -> die (name ++ " may be read before it has a value.")
    Right program -> do
      workers <- getNumProcessors
      setNumCapabilities workers
      found <- findCrashesWith workers range depth program
      if null found
        then putStrLn ("No crash found, with inputs from " ++ show (lo range) ++ " to " ++ show (hi range) ++ " and at most " ++ show depth ++ " decisions.")
        else mapM_ (putStrLn . report) found
