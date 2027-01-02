module Safe (Email, email, text) where
newtype Email = Email { text :: String } deriving (Show, Read)
email :: String -> Maybe Email
email s = if '@' `elem` s then Just (Email s) else Nothing
