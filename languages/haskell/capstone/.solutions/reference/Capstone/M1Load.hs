module Capstone.M1Load where

import A01.Ex10Store (Name)
import A02.Ex08Expressions (Cond (..), Expr (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import A06.Ex10ParsePrograms (parseProgram)
import Control.Monad (foldM)

-- | Why a text can't be loaded.
data Problem
  = NotAProgram
  | Unassigned Name -- this variable may be read before it has a value
  deriving (Eq, Show)

load :: String -> Either Problem Program
load text = case parseProgram text of
  Nothing -> Left NotAProgram
  Just program -> program <$ assigned (inputs program) (body program)

-- The fold carries the variables that certainly have a value so far. The first problem ends
-- it, because Either stops there (aspect 06). Nothing here checks for that.

-- | Which variables certainly have a value after these statements, if these had one before?
assigned :: [Name] -> [Stmt] -> Either Problem [Name]
assigned = foldM step
  where
    step known statement = case statement of
      name := e -> (name : known) <$ uses known e
      Assert c -> known <$ condition known c
      If c yes no -> do
        condition known c
        afterYes <- assigned known yes
        afterNo <- assigned known no
        pure (filter (`elem` afterNo) afterYes)
      -- The block may never run, so what it assigns doesn't count afterwards.
      While c block -> do
        condition known c
        known <$ assigned known block
    condition known (Rel _ a b) = uses known a >> uses known b
    uses _ (Lit _) = Right ()
    uses known (Var name)
      | name `elem` known = Right ()
      | otherwise = Left (Unassigned name)
    uses known (Arith _ a b) = uses known a >> uses known b
