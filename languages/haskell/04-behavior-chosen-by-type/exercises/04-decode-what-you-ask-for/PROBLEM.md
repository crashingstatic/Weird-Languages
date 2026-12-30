# Exercise 04: Decode What You Ask For

## What you're learning

An object carries its methods, so you need an object before you can call one. That's a
problem for decoding, where the object is what you're trying to get. So most languages wire
decoders together by hand:

```c
// message: list of (port, flag, list of bytes)
if (p >= end) return -1;
size_t n = *p++;
for (size_t i = 0; i < n; i++) {
    if (end - p < 4) return -1;            // port + flag + count
    out[i].port = p[0] << 8 | p[1];
    out[i].flag = p[2];                    // what if this is 7?
    size_t k = p[3];
    p += 4;
    if (end - p < k) return -1;            // forget this one and it's a CVE
    ...
```

Every new message format needs new code like this, and every one is a new chance to forget a
check.

A type class can look at the type of the **result**. You say what you want, and GHC builds
the decoder for it out of the instances. This function never needs to be written:

```haskell
decodeAll bytes :: Maybe [((Word16, Bool), [Word8])]
```

(Rust can do this too, with traits. It's how `parse` and `collect` work.)

## The problem

`decode` reads one value from the front of some bytes. It gives the value and the bytes that
are left, or `Nothing` if the bytes don't fit. The format is the one from exercise 03.

Write the instances for `Word16`, `Bool`, pairs and lists. Then write `decodeAll`, which
decodes a whole message and refuses one that has bytes left over.

A list may claim to have more items than there are bytes. Notice that you don't need a
separate check for that. Reading an item that isn't there already gives `Nothing`.

## The interface

```haskell
class Decode a where
  decode :: [Word8] -> Maybe (a, [Word8])

decodeAll :: Decode a => [Word8] -> Maybe a
```

## Hints

- `fromIntegral` turns a `Word8` into a `Word16`. Convert before you multiply by 256,
  because 256 doesn't fit in a `Word8`.
- Numbers can be patterns: `decode (1 : rest) = ...`.
- For pairs, call `decode` twice. The second call gets what the first one left. GHC knows
  which decoder each call needs, because the results end up in a pair `(a, b)`.
- For lists, write a helper that reads a given number of items.

## Run the tests

From `languages/haskell/`:

```bash
./check 04/04
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex04DecodeWhatYouAskFor.hs`.
