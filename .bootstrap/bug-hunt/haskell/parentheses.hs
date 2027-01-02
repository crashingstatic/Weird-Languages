import System.CPUTime
import Control.Monad
import System.IO
data M = J Int | M :+: Int | M :*: M deriving (Show, Read)
infixl 6 :+:
infixl 7 :*:
data Plain = P Int deriving (Show, Read)
time a = do { s <- getCPUTime; _ <- a; e <- getCPUTime; pure ((e - s) `div` 1000000000) }
main = do
  hSetBuffering stdout LineBuffering
  forM_ [2 .. 6 :: Int] $ \n -> do { ms <- time (print (read (replicate n '(' ++ "J 5" ++ replicate n ')') :: M)); putStrLn (show n ++ " parentheses, infix constructors: " ++ show ms ++ " ms") }
  forM_ [4, 8, 12, 16, 18 :: Int] $ \n -> do { ms <- time (print (read (replicate n '(' ++ "P 5" ++ replicate n ')') :: Plain)); putStrLn (show n ++ " parentheses, no infix: " ++ show ms ++ " ms") }
