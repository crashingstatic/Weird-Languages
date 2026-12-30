module A06.Ex01ActionsInAList where

-- | Things you could do, each with a name.
type Menu = [(String, IO ())]

-- | The actions with one of these names, in the order of the menu. This only picks them.
chosen :: [String] -> Menu -> [IO ()]
chosen names menu = [action | (name, action) <- menu, _]

-- | One action that does all of these, from first to last.
inOrder :: [IO ()] -> IO ()
inOrder = foldr _ _

-- | One action that does the same thing n times.
times :: Int -> IO () -> IO ()
times n action = inOrder _
