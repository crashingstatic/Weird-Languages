module A06.Ex01ActionsInAList where

-- | Things you could do, each with a name.
type Menu = [(String, IO ())]

-- | The actions with one of these names, in the order of the menu. This only picks them.
chosen :: [String] -> Menu -> [IO ()]
chosen names menu = [action | (name, action) <- menu, name `elem` names]

-- A sequence of actions is a fold over a list, like a sum. >> takes the place of +, and
-- the action that does nothing takes the place of 0.

-- | One action that does all of these, from first to last.
inOrder :: [IO ()] -> IO ()
inOrder = foldr (>>) (pure ())

-- A loop, written as an ordinary function. No syntax was needed for it.

-- | One action that does the same thing n times.
times :: Int -> IO () -> IO ()
times n action = inOrder (replicate n action)
