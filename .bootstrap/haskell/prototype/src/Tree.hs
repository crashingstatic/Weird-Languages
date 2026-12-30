-- | Aspect 03, exercises 09-10 and aspect 06, exercise 07. A lazy tree of choices.
module Tree where

import Control.Monad (ap)

data Tree a = Leaf a | Fork (Tree a) (Tree a) | Dead deriving (Show)

dfs :: Tree a -> [a]
dfs t = go t [] where
  go (Leaf a) k = a : k
  go (Fork l r) k = go l (go r k)
  go Dead k = k

bfs :: Tree a -> [a]
bfs t = go [t] where
  go [] = []
  go level = [a | Leaf a <- level] ++ go (concat [[l, r] | Fork l r <- level])

cutoff :: Int -> Tree a -> Tree a
cutoff n (Fork l r) | n <= 0 = Dead
                    | otherwise = Fork (cutoff (n - 1) l) (cutoff (n - 1) r)
cutoff _ t = t

unfoldTree :: (s -> Either (Maybe a) (s, s)) -> s -> Tree a
unfoldTree step s = case step s of
  Left (Just a) -> Leaf a
  Left Nothing -> Dead
  Right (l, r) -> Fork (unfoldTree step l) (unfoldTree step r)

instance Functor Tree where
  fmap f (Leaf a) = Leaf (f a)
  fmap f (Fork l r) = Fork (fmap f l) (fmap f r)
  fmap _ Dead = Dead
instance Applicative Tree where pure = Leaf; (<*>) = ap
instance Monad Tree where
  Leaf a >>= k = k a
  Fork l r >>= k = Fork (l >>= k) (r >>= k)
  Dead >>= _ = Dead
