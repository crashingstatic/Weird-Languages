module Main (main) where

import A07.Ex05TestWithoutMocks
import Control.Monad.State (StateT, evalStateT, lift)
import TestKit

-- Another host, to see that your code works on any of them. Its clock always says 5000.
newtype Stopped a = Stopped (StateT () IO a)
  deriving (Functor, Applicative, Monad)

instance Host Stopped where
  currentTime = Stopped (pure 5000)
  record line = Stopped (lift (line `shouldBe` "work took 0s"))

main :: IO ()
main = exercise $ do
  it "the fake clock shows one time after the other" $
    fst (simulate [10, 20, 30] ((,,) <$> currentTime <*> currentTime <*> currentTime)) `shouldBe` (10, 20, 30)
  it "the last time stays" $ fst (simulate [10, 20] (currentTime >> currentTime >> currentTime)) `shouldBe` 20
  it "the fake log keeps its lines in order" $ simulate [] (record "a" >> record "b") `shouldBe` ((), ["a", "b"])
  it "a look at the clock doesn't change the log" $ snd (simulate [1, 2] (record "a" >> currentTime >> record "b")) `shouldBe` ["a", "b"]
  it "a new session is good, and nothing is logged" $ simulate [1000] (checkSession "ana" 1000) `shouldBe` (True, [])
  it "it's still good after exactly an hour" $ simulate [4600] (checkSession "ana" 1000) `shouldBe` (True, [])
  it "a second later, it isn't" $ simulate [4601] (checkSession "ana" 1000) `shouldBe` (False, ["session of ana expired"])
  it "timed logs how long it took, and gives the result" $
    simulate [100, 107] (timed "backup" (pure 'x')) `shouldBe` ('x', ["backup took 7s"])
  it "timed writes its line after what the action logs" $
    snd (simulate [100, 107] (timed "backup" (record "copying"))) `shouldBe` ["copying", "backup took 7s"]
  it "one timed inside another" $
    snd (simulate [0, 1, 4, 9] (timed "outer" (timed "inner" (pure ())))) `shouldBe` ["inner took 3s", "outer took 9s"]
  it "the same code runs on a host it has never seen" $ do
    let Stopped action = (,) <$> timed "work" (pure 'x') <*> checkSession "ana" 5000
    result <- evalStateT action ()
    result `shouldBe` ('x', True)
