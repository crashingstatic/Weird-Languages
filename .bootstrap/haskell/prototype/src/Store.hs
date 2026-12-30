-- | Aspect 01, exercise 10. A store that works for any kind of value.
module Store where

type Name = String
type Store v = [(Name, v)]

readVar :: Name -> Store v -> Maybe v
readVar = lookup

writeVar :: Name -> v -> Store v -> Store v
writeVar n v s = (n, v) : filter ((/= n) . fst) s
