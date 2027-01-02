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
  decode = _

-- | 1 is True and 0 is False. Nothing else is a Bool.
instance Decode Bool where
  decode = _

-- | The first part, then the second.
instance (Decode a, Decode b) => Decode (a, b) where
  decode = _

-- | One byte for the number of items, then the items.
instance Decode a => Decode [a] where
  decode = _

-- | Decode a whole message. Bytes left at the end mean that something is wrong.
decodeAll :: Decode a => [Word8] -> Maybe a
decodeAll = _
