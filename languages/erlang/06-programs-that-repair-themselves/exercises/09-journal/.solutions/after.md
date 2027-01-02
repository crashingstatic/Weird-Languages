Whoever writes the whole state each time puts everything at risk each time. It may be all right for years. If
you only add something at the end, a failure can only hit what you haven't promised yet.

Each record says how long it is, as in 01/10, but a length isn't enough. A file of the right size can have
zeros where the value should be, so a checksum has to say whether it's really all there. Did yours accept
eight zeros? The CRC of nothing is 0.

When you open the file, you need to cut off the broken end. If you don't, everything after it is lost next
time, although you said `ok` to it. If you only write over it, a part of the old record can stay behind, and
somebody else has chosen what's in it.

Databases work like this inside: first the log, and then everything else. To write a new file and rename it is
right, too, but each entry then costs as much as all of them.

What should `open` do if entry 3 of 10 is damaged? No power failure does that. The solution drops all entries
from there on, without a word. Is that what you'd want for your money?
