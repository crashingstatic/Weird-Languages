module A04.Ex08Render where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..))
import A02.Ex09Statements (Program (..), Stmt (..))
import Data.List (intercalate)

-- Later aspects and the capstone import this module, so keep this class as it is.

-- | Types that can be written as source text.
class Render a where
  render :: a -> String

-- TASK: write these instances. PROBLEM.md says what the text looks like.

instance Render ArithOp where
  render = _

instance Render RelOp where
  render = _

instance Render Expr where
  render = _

instance Render Cond where
  render = _

instance Render Stmt where
  render = _

instance Render Program where
  render = _
