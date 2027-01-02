-- | A second interpreter for the tests, which can't get stuck in a loop. You don't need to
-- read it.
module Slowly (slowly, finishes) where

import A01.Ex10Store (Store, writeVar)
import A02.Ex08Expressions (Cond, Fault (..), evalCond, evalExpr)
import A02.Ex09Statements (Stmt (..))
import Data.Maybe (isJust)

-- | Run some statements, for at most this many decisions. Gives the decisions, in order, and
-- how it ended. Gives Nothing if that wasn't enough.
slowly :: Int -> [Stmt] -> Store Int -> Maybe ([(Cond, Bool)], Either Fault (Store Int))
slowly _ [] store = Just ([], Right store)
slowly fuel (statement : rest) store = case statement of
  name := e -> either (\fault -> Just ([], Left fault)) (\n -> slowly fuel rest (writeVar name n store)) (evalExpr store e)
  If c yes no -> decide c (yes ++ rest) (no ++ rest)
  While c block -> decide c (block ++ statement : rest) rest
  Assert c
    | fuel > 0, evalCond store c == Right False -> Just ([(c, False)], Left (AssertFailed c))
    | otherwise -> decide c rest rest
  where
    decide c yes no
      | fuel <= 0 = Nothing
      | otherwise = case evalCond store c of
          Left fault -> Just ([], Left fault)
          Right answer -> case slowly (fuel - 1) (if answer then yes else no) store of
            Nothing -> Nothing
            Just (decisions, end) -> Just ((c, answer) : decisions, end)

-- | Does it end within this many decisions?
finishes :: Int -> [Stmt] -> Store Int -> Bool
finishes fuel statements store = isJust (slowly fuel statements store)
