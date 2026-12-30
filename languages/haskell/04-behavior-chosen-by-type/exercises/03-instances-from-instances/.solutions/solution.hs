module A04.Ex03InstancesFromInstances where

import Data.Word (Word16, Word8)

-- | Types that can be written as bytes.
class Encode a where
  encode :: a -> [Word8]

instance Encode Word8 where
  encode byte = [byte]

-- | Two bytes, with the larger part first.
instance Encode Word16 where
  encode n = [fromIntegral (n `div` 256), fromIntegral (n `mod` 256)]

instance Encode Bool where
  encode True = [1]
  encode False = [0]

-- Each `encode` on the right belongs to a different type. GHC knows which one to use from
-- the types of a, b and the items.

-- | The first part, then the second.
instance (Encode a, Encode b) => Encode (a, b) where
  encode (a, b) = encode a ++ encode b

-- | One byte for the number of items, then the items.
instance Encode a => Encode [a] where
  encode items = fromIntegral (length items) : concatMap encode items
