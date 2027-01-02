-- | For tests about laws. You don't need to read it.
module LawKit (holds, catchesABug, samples) where

import Control.Exception (throwIO)
import Test.Hspec (Expectation, expectationFailure)
import Test.QuickCheck
import Test.QuickCheck.Gen (unGen)
import Test.QuickCheck.Random (mkQCGen)

-- | The law must pass 300 random tests. The seed is fixed, so a run can be repeated.
holds :: Testable law => law -> Expectation
holds law = do
  result <- quietCheck 300 law
  case result of
    Success {} -> pure ()
    Failure {theException = Just problem} -> throwIO problem
    GaveUp {numTests = n} -> expectationFailure ("only " ++ show n ++ " random inputs met the law's condition, so it says too little")
    _ -> expectationFailure (trim (output result))

-- | The law is being tested on something broken, so it must say False. A law that crashes
-- hasn't caught anything.
catchesABug :: Testable law => law -> Expectation
catchesABug law = do
  result <- quietCheck 1000 law
  case result of
    Failure {theException = Just problem} -> throwIO problem
    Failure {} -> pure ()
    _ -> expectationFailure ("your law accepts this broken version, after " ++ show (numTests result) ++ " tests")

quietCheck :: Testable law => Int -> law -> IO Result
quietCheck n = quickCheckWithResult stdArgs {chatty = False, maxSuccess = n, replay = Just (mkQCGen 2024, 0)}

trim :: String -> String
trim = unlines . filter (not . null) . lines

-- | Some random values, always the same ones.
samples :: Int -> Gen a -> [a]
samples n gen = unGen (vectorOf n (sized (\_ -> choose (0, 60) >>= (`resize` gen)))) (mkQCGen 2024) 30
