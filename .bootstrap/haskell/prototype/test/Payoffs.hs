{-# LANGUAGE GADTs #-}
-- | The "much easier in Haskell" exercises, solved, to show each one is really short.
-- Two are proved by Checks.hs instead: one evaluator with three meanings (04/09)
-- and the parser for the whole language (06/10).
module Main where

import Control.Concurrent
import Control.Concurrent.STM
import Control.Monad
import Data.Array (listArray)
import qualified Data.Array as A
import Data.List (sort)
import qualified Data.Map as Map
import Data.Map (Map, (!))
import Data.Word
import System.Exit
import System.Timeout

-- 03/06. Edit distance. The table is defined in terms of itself; no fill order.
distance :: String -> String -> Int
distance a b = table A.! (0, 0)
  where
    (m, n) = (length a, length b)
    (as, bs) = (listArray (0, m - 1) a, listArray (0, n - 1) b)
    table = listArray ((0, 0), (m, n)) [cell i j | i <- [0 .. m], j <- [0 .. n]]
    cell i j
      | i == m = n - j
      | j == n = m - i
      | as A.! i == bs A.! j = table A.! (i + 1, j + 1)
      | otherwise = 1 + minimum [table A.! (i + 1, j), table A.! (i, j + 1), table A.! (i + 1, j + 1)]

-- 03/08. A spreadsheet. Each formula reads the finished sheet.
evaluateSheet :: Map String (Map String Int -> Int) -> Map String Int
evaluateSheet formulas = finished where finished = fmap ($ finished) formulas

-- 04/04. The type you ask for picks the decoder.
class Decode a where decode :: [Word8] -> Maybe (a, [Word8])

instance Decode Word8 where
  decode (b : rest) = Just (b, rest)
  decode [] = Nothing
instance Decode Bool where
  decode bytes = do
    (b, rest) <- decode bytes
    Just (b /= (0 :: Word8), rest)
instance (Decode a, Decode b) => Decode (a, b) where
  decode bytes = do
    (a, rest) <- decode bytes
    (b, rest') <- decode rest
    Just ((a, b), rest')
instance Decode a => Decode [a] where  -- one length byte, then the items
  decode bytes = do
    (n, rest) <- decode bytes
    items (n :: Word8) rest
    where
      items 0 rest = Just ([], rest)
      items n rest = do
        (x, rest') <- decode rest
        (xs, rest'') <- items (n - 1) rest'
        Just (x : xs, rest'')

-- 06/06. SICP 4.3.2, multiple dwelling. Lists are the nondeterminism.
dwellings :: [[Int]]
dwellings = do
  floors@[baker, cooper, fletcher, miller, smith] <- replicateM 5 [1 .. 5]
  guard (sort floors == [1 .. 5] && baker /= 5 && cooper /= 1 && fletcher `notElem` [1, 5])
  guard (miller > cooper && abs (smith - fletcher) /= 1 && abs (fletcher - cooper) /= 1)
  pure floors

-- 08/05. No runtime tags, and an ill-typed term is a compile error.
data Term a where
  Number :: Int -> Term Int
  Plus :: Term Int -> Term Int -> Term Int
  Less :: Term Int -> Term Int -> Term Bool
  Choose :: Term Bool -> Term a -> Term a -> Term a

eval :: Term a -> a
eval (Number n) = n
eval (Plus a b) = eval a + eval b
eval (Less a b) = eval a < eval b
eval (Choose c a b) = if eval c then eval a else eval b

-- 08/06-07. Transactions that wait, joined by `orElse`.
withdraw :: TVar Int -> Int -> STM ()
withdraw account amount = do
  balance <- readTVar account
  when (balance < amount) retry
  writeTVar account (balance - amount)

-- 08/09-10. Workers stop when the queue is empty and nobody is busy.
data Tree a = Leaf a | Fork (Tree a) (Tree a)

parallelLeaves :: Int -> Tree a -> IO [a]
parallelLeaves workers root = do
  queue <- newTVarIO [root]
  busy <- newTVarIO (0 :: Int)
  found <- newTVarIO []
  let next = readTVar queue >>= \q -> case q of
        t : rest -> Just t <$ (writeTVar queue rest >> modifyTVar' busy (+ 1))
        [] -> readTVar busy >>= \b -> if b == 0 then pure Nothing else retry
      expand (Leaf a) = modifyTVar' found (a :)
      expand (Fork l r) = modifyTVar' queue ([l, r] ++)
      work = atomically next >>= maybe (pure ()) (\t -> atomically (expand t >> modifyTVar' busy (subtract 1)) >> work)
  finished <- replicateM workers newEmptyMVar
  forM_ finished (\done -> forkIO (work >> putMVar done ()))
  mapM_ takeMVar finished
  readTVarIO found

main :: IO ()
main = do
  a <- newTVarIO 0
  b <- newTVarIO 0
  got <- newEmptyMVar
  _ <- forkIO (atomically (("a" <$ withdraw a 5) `orElse` ("b" <$ withdraw b 5)) >>= putMVar got)
  threadDelay 20000
  stillWaiting <- isEmptyMVar got
  atomically (modifyTVar' b (+ 5))
  paidFrom <- timeout 2000000 (takeMVar got)
  let build :: Int -> Int -> Tree Int
      build 0 n = Leaf n
      build d n = Fork (build (d - 1) (2 * n)) (build (d - 1) (2 * n + 1))
  runs <- replicateM 200 (timeout 5000000 (sort <$> parallelLeaves 4 (build 8 0)))
  results <- forM
    [ ("edit distance", distance "kitten" "sitting" == 3 && distance (replicate 300 'a') (replicate 200 'a' ++ "b") == 100)
    , ("spreadsheet", evaluateSheet (Map.fromList [("total", \s -> s ! "a" + s ! "b"), ("b", \s -> s ! "a" * 2), ("a", const 7)]) ! "total" == 21)
    , ("decode by result type", decode [1, 2, 5, 9] == Just ((True, [5, 9 :: Word8]), []))
    , ("multiple dwelling", dwellings == [[3, 2, 4, 5, 1]])
    , ("typed terms", eval (Choose (Less (Number 1) (Plus (Number 1) (Number 1))) (Number 10) (Number 20)) == 10)
    , ("orElse waits, then takes from b", stillWaiting && paidFrom == Just "b")
    , ("worker pool, 200 runs", all (== Just [0 .. 255]) runs)
    ] (\(label, ok) -> putStrLn (label ++ ": " ++ (if ok then "ok" else "FAILED")) >> pure ok)
  if and results then putStrLn "All payoffs work." else exitFailure
