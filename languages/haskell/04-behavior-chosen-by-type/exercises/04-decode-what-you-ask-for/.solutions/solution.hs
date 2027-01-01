module A04.Ex04DecodeWhatYouAskFor where

import Data.Word (Word16, Word8)

-- | Types that can be read from bytes. The answer comes with the bytes that are left, or
-- it's Nothing if the bytes don't fit.
class Decode a where
  decode :: [Word8] -> Maybe (a, [Word8])

instance Decode Word8 where
  decode [] = Nothing
  decode (byte : rest) = Just (byte, rest)

-- | Two bytes, with the larger part first.
instance Decode Word16 where
  decode (high : low : rest) = Just (256 * fromIntegral high + fromIntegral low, rest)
  decode _ = Nothing

-- | 1 is True and 0 is False. Nothing else is a Bool.
instance Decode Bool where
  decode (1 : rest) = Just (True, rest)
  decode (0 : rest) = Just (False, rest)
  decode _ = Nothing

-- `decode` has no argument that says what to look for. The type of the answer says it,
-- so asking for a pair is what makes this instance run the decoders for a and b.

-- | The first part, then the second.
instance (Decode a, Decode b) => Decode (a, b) where
  decode bytes = case decode bytes of
    Nothing -> Nothing
    Just (a, rest) -> case decode rest of
      Nothing -> Nothing
      Just (b, rest') -> Just ((a, b), rest')

-- There's no check for a list that claims too many items. Reading an item that isn't there
-- already gives Nothing.

-- | One byte for the number of items, then the items.
instance Decode a => Decode [a] where
  decode [] = Nothing
  decode (size : bytes) = items size bytes
    where
      items 0 rest = Just ([], rest)
      items n rest = case decode rest of
        Nothing -> Nothing
        Just (x, rest') -> case items (n - 1) rest' of
          Nothing -> Nothing
          Just (xs, rest'') -> Just (x : xs, rest'')

-- | Decode a whole message. Bytes left at the end mean that something is wrong.
decodeAll :: Decode a => [Word8] -> Maybe a
decodeAll bytes = case decode bytes of
  Just (answer, []) -> Just answer
  _ -> Nothing
