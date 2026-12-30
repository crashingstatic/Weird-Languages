module A06.Ex03DoNotation where

import A01.Ex10Store (Store, readVar)
import A02.Ex08Expressions (Cond (..), Expr (..), Fault (..), arith, rel)

-- | evalExpr from 02/08 again.
evaluate :: Store Int -> Expr -> Either Fault Int
evaluate _ (Lit n) = pure n
evaluate store (Var name) = case readVar name store of
  Nothing -> Left (Unbound name)
  Just n -> pure n
evaluate store (Arith op a b) = do
  x <- evaluate store a
  y <- _
  pure _

-- | evalCond from 02/08, written with >>= so you can see what `do` stands for.
decide :: Store Int -> Cond -> Either Fault Bool
decide store (Rel op a b) =
  evaluate store a >>= \x ->
    _ >>= \y ->
      _
