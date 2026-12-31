module Main (main) where

import A02.Ex09Statements (Program (..))
import A03.Ex09TreeOfChoices (Tree (..), bfs)
import A03.Ex10Bisect (Interval (..))
import A05.Ex09RandomPrograms (programs)
import A06.Ex10ParsePrograms (parseProgram)
import A08.Ex08ConfirmedFindings (report)
import Capstone.M6Confirm (findCrashes)
import Capstone.M8Parallel
import Control.Monad (replicateM)
import Data.Maybe (mapMaybe)
import LawKit
import System.IO.Unsafe (unsafePerformIO)
import Tame
import Test.QuickCheck (Gen, chooseInt, frequency)
import TestKit
import Threads

main :: IO ()
main = exercise $ do
  it "one answer" $ bfsWith 2 Just (Leaf 'a') >>= (`shouldBe` "a")
  it "an answer near the top comes first" $
    bfsWith 2 Just (Fork (Fork (Fork (Leaf 'd') (Leaf 'e')) (Leaf 'b')) (Leaf 'a')) >>= (`shouldBe` "abde")
  it "on the same level, the left one comes first" $
    bfsWith 2 Just (Fork (Fork (Leaf 'a') (Leaf 'b')) (Fork (Leaf 'c') (Leaf 'd'))) >>= (`shouldBe` "abcd")
  it "leaves out what the function leaves out" $
    bfsWith 2 half (Fork (Fork (Leaf 4) (Leaf 3)) (Fork Dead (Leaf 2))) >>= (`shouldBe` [2, 1])
  it "one, two and eight workers find the same as bfs, in 60 random trees" $ do
    let trees = samples 60 (tree 7)
    found <- traverse (\workers -> traverse (bfsWith workers half) trees) [1, 2, 8]
    found `shouldBe` replicate 3 (map (mapMaybe half . bfs) trees)
  it "two workers can use the function at the same time" $ do
    meeting <- newMeeting
    let meetThere side = unsafePerformIO (Just side <$ meet meeting side)
    bfsWith 2 meetThere (Fork (Leaf True) (Leaf False)) >>= (`shouldBe` [True, False])
  it "a crash that's too many decisions away isn't found" $ do
    let deep = program "input n; if (n < 5) { assert(n != 3); }"
    found <- traverse (\depth -> length <$> findCrashesWith 2 bytes depth deep) [1, 2]
    found `shouldBe` [0, 1]
  it "one worker and eight find the same crashes, in the same order" $ do
    runs <- traverse (\workers -> map report <$> findCrashesWith workers bytes 40 loop) [1, 8]
    runs `shouldBe` replicate 2 (map report (findCrashes bytes 40 loop))
  it "ten times in a row" $ do
    runs <- replicateM 10 (map report <$> findCrashesWith 8 bytes 12 many)
    runs `shouldBe` replicate 10 (map report (findCrashes bytes 12 many))
  it "the same crashes as findCrashes, in random programs" $ do
    let random = filter isTame (samples 60 programs)
    found <- traverse (fmap (map report) . findCrashesWith 4 small 6) random
    found `shouldBe` map (map report . findCrashes small 6) random
  where
    bytes = Interval 0 255
    small = Interval 0 15
    half n = if even n then Just (n `div` 2) else Nothing :: Maybe Int
    loop = program "input n, key; i = 0; while (i < n) { i = i + 1; } if (key * key == 7 * n + 4) { assert(i != 11); }"
    many = program "input n, m; i = 0; while (i < n) { i = i + 1; assert(m != i); } assert(m != n + 3);"
    program :: String -> Program
    program text = case parseProgram text of
      Just p -> p
      Nothing -> error ("the parser from 06/10 can't read this: " ++ text)

-- | A random tree with at most this many levels of choices.
tree :: Int -> Gen (Tree Int)
tree depth =
  frequency
    [ (2, Leaf <$> chooseInt (0, 99)),
      (1, pure Dead),
      (if depth > 0 then 6 else 0, Fork <$> tree (depth - 1) <*> tree (depth - 1))
    ]
