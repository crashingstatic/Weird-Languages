{-# LANGUAGE ScopedTypeVariables, GeneralizedNewtypeDeriving #-}
module Main where
import Control.Exception; import Data.IORef; import Data.Int; import Data.Word; import System.IO; import qualified Data.Map as M; import Control.Concurrent; import System.Timeout; import System.Mem; import GHC.Stats; import Control.Monad
import Safe (Email, email, text)
t :: Show a => String -> IO a -> IO ()
t l a = do { r <- timeout 5000000 (try (a >>= \x -> evaluate (length (show x)) >> pure x)); putStrLn (take 62 (l ++ repeat ' ') ++ either (\(e :: SomeException) -> "exception: " ++ takeWhile (/= '\n') (show e)) show' (sequence r)) } where show' = maybe "too long" show
checked :: Int -> Int
checked n = if n > 100 then error "too much" else n
data Payment = Payment { amount :: Int, note :: String }
pay :: Int -> IO String
pay n = do { let { ok = checked n }; let { p = Payment ok "rent" }; pure ("paid: " ++ note p) }
parse :: String -> Either String Int
parse s = Right (read s)
main :: IO ()
main = do
  t "a check inside a value that nobody looks at" (pay 5000)
  t "try around pure: the error gets out" (do { r <- try (pure (read "x" :: Int)); pure (either (\(e :: SomeException) -> "caught") (const "no error seen") r) })
  t "fromIntegral: 2^32 + 5 as Int32, 300 as Word8, -1 as Word" (pure (fromIntegral (2^32 + 5 :: Int) :: Int32, fromIntegral (300 :: Int) :: Word8, fromIntegral (-1 :: Int) :: Word16))
  t "exported field: change a checked value" (pure (fmap (\e -> e { text = "no at sign" }) (email "a@b")))
  t "derived Read: make one without the check" (pure (read "Email {text = \"evil\"}" :: Email))
  t "NaN" (let n = read "NaN" :: Double in pure (n > 100, n <= 100, M.size (M.fromList [(n, 1), (n, 2 :: Int)]), M.lookup n (M.fromList [(n, 1 :: Int)])))
  t "read deep parentheses, 12" (pure (read (replicate 12 '(' ++ "5" ++ replicate 12 ')') :: Maybe' ))
  t "read deep parentheses, 30" (pure (read (replicate 30 '(' ++ "J 5" ++ replicate 30 ')') :: Maybe' ))
  t "withFile + hGetContents" (withFile "/etc/hostname" ReadMode hGetContents)
  t "forkIO: an exception in another thread" (do { v <- newIORef "audit on"; _ <- forkIO (do { _ <- evaluate (1 `div` (0 :: Int)); writeIORef v "x" }); threadDelay 100000; pure "main goes on" })
  t "secret in a derived Show" (pure (User "ann" "tulip"))
  t "division: (-7) `mod` 5, `rem`" (pure ((-7) `mod` 5 :: Int, (-7) `rem` 5 :: Int))
  t "toEnum / minBound abs" (pure (abs (minBound :: Int) < 0))
  t "genericLength Word8 overflow" (pure (sum (replicate 300 1) :: Word8))
  c <- newIORef (0 :: Int); forM_ [1 .. 3000000 :: Int] (\_ -> modifyIORef c (+ 1)); s <- getRTSStatsEnabled
  when s (getRTSStats >>= \st -> putStrLn ("modifyIORef 3,000,000 times: max live bytes " ++ show (max_live_bytes st)))
data User = User { name :: String, password :: String } deriving Show
data Maybe' = J Int | Maybe' :+: Int | Maybe' :*: Maybe' deriving (Show, Read)
infixl 6 :+:
infixl 7 :*:
