module A01.Ex10Store where

-- | The name of a variable.
type Name = String

-- | What each variable holds. `v` is the type of the values.
type Store v = [(Name, v)]

-- `v` never gets a condition such as Eq or Show, so nothing here can depend on what the
-- values are. That's what lets the capstone put formulas in the same store.

-- Clojure's `lookup-var` needed `contains?`, because a variable can hold `nil` or `false`.
-- `Nothing` can't be mixed up with a value: a variable that holds it gives `Just Nothing`.

readVar :: Name -> Store v -> Maybe v
readVar = lookup

-- "Assignment" makes a new store. The old one is still there for anyone holding it,
-- which is how the capstone can follow both sides of an `if` at once.

writeVar :: Name -> v -> Store v -> Store v
writeVar name value store = (name, value) : filter other store
  where
    other (existing, _) = existing /= name
