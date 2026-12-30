{-# LANGUAGE TypeFamilies, DataKinds #-}
-- | The capstone: everything above, assembled.
module Symbolic where

import Control.Monad.State
import Data.List (sortOn)
import Data.Maybe (fromMaybe, isJust, listToMaybe, mapMaybe)
import Domain
import Machine
import Store
import Syntax
import Tree

-- M2: a machine whose values are expressions and whose branches fork
data Path = Path { range :: Interval, store :: Store Expr, condition :: [Cond], crashed :: Maybe Cond } deriving (Show)
newtype Sym a = Sym { unSym :: StateT Path Tree (Maybe a) }
instance Functor Sym where fmap f (Sym m) = Sym (fmap (fmap f) m)
instance Applicative Sym where pure = Sym . pure . Just; f <*> a = f >>= \g -> fmap g a
instance Monad Sym where Sym m >>= k = Sym (m >>= maybe (pure Nothing) (unSym . k))  -- a crash ends the path

type Model = Store Int

instance Machine Sym where
  type Value Sym = Expr
  getVar x = Sym (gets (Just . fromMaybe (Var x) . readVar x . store))
  setVar x v = Sym (Just <$> modify (\p -> p { store = writeVar x v (store p) }))
  branch op a b = Sym (Just <$> StateT (\p -> Fork (assume True p) (assume False p)))
    where c = Rel op a b
          assume want p
            | Just known <- decided c = if known == want then Leaf (want, p) else Dead
            | otherwise = let p' = p { condition = (if want then c else opposite c) : condition p }
                          in if isJust (solve (range p) (condition p')) then Leaf (want, p') else Dead   -- M5: prune
  crash c = Sym (Nothing <$ modify (\p -> p { crashed = Just c }))

decided :: Cond -> Maybe Bool
decided (Rel op (Lit a) (Lit b)) = Just (rel op a b)
decided _ = Nothing

-- | Every input ranges over the given interval, e.g. @Interval 0 255@ for bytes.
paths :: Interval -> Program -> Tree Path
paths r (Program _ ss) = execStateT (unSym (exec ss)) (Path r [] [] Nothing)

-- M4: branch and prune
type Box = Store Interval

holds :: Box -> Cond -> Maybe Bool
holds box (Rel op a b) = do
  x <- evalIn (`readVar` box) a
  y <- evalIn (`readVar` box) b
  case op of
    Lt | hi x < lo y -> Just True | lo x >= hi y -> Just False
    Le | hi x <= lo y -> Just True | lo x > hi y -> Just False
    Eq | lo x == hi x && x == y -> Just True | hi x < lo y || hi y < lo x -> Just False
    Ne -> not <$> holds box (Rel Eq a b)
    _ -> Nothing

search :: [Cond] -> Box -> Tree Model
search cs = unfoldTree step where
  step box
    | any ((== Just False) . holds box) cs = Left Nothing
    | all ((== Just True) . holds box) cs = Left (Just [(n, lo i) | (n, i) <- box])
    | otherwise = case sortOn (\(_, i) -> lo i - hi i) box of
        (n, Interval a b) : _ | a < b -> let m = (a + b) `div` 2 in
          Right (writeVar n (Interval a m) box, writeVar n (Interval (m + 1) b) box)
        _ -> Left Nothing

solve :: Interval -> [Cond] -> Maybe Model
solve r cs = listToMaybe (dfs (search cs [(n, r) | n <- foldr add [] (concatMap vars cs)]))
  where vars (Rel _ a b) = names a ++ names b
        names (Var x) = [x]
        names (Arith _ a b) = names a ++ names b
        names _ = []
        add x xs = if x `elem` xs then xs else x : xs

-- M6: only a replay on the ordinary machine can turn a candidate into a confirmed finding
data Status = Candidate | Confirmed
data Finding (s :: Status) = Finding { input :: Model, failing :: Cond } deriving (Show, Eq)

candidates :: Interval -> Int -> Program -> [Finding 'Candidate]
candidates r depth p = mapMaybe finding (bfs (cutoff depth (paths r p))) where
  finding path = do
    c <- crashed path
    m <- solve r (condition path)
    pure (Finding [(n, fromMaybe (lo r) (readVar n m)) | n <- inputs p] c)

confirm :: Program -> Finding 'Candidate -> Maybe (Finding 'Confirmed)
confirm p (Finding i _) = case evalStateT (exec (body p) :: Concrete ()) i of
  Left (AssertFailed c) -> Just (Finding i c)
  _ -> Nothing

findCrashes :: Interval -> Int -> Program -> [Finding 'Confirmed]
findCrashes r depth p = mapMaybe (confirm p) (candidates r depth p)
