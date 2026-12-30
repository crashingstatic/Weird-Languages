{-# LANGUAGE DataKinds #-}

module A08.Ex03DoorStates (DoorState (..), Door, history, newDoor, open, close, lock, unlock) where

-- | The states of a door. `DataKinds` lets us use these three inside types.
data DoorState = Open | Closed | Locked

-- | A door with a code, and everything that's happened to it. `state` can only be one of
-- the three above.
data Door (state :: DoorState) = Door Int [String]

-- | What happened to a door, in order.
history :: Door state -> [String]
history (Door _ events) = events

-- | Write down an event. This can give a door any state, so it isn't exported.
note :: String -> Door before -> Door after
note event (Door code events) = Door code (events ++ [event])

-- Read the types and you have the diagram: every arrow is a change that's allowed. No
-- function checks the state of a door, because there's no wrong state to find.

-- | A new door, with this code. It starts closed.
newDoor :: Int -> Door Closed
newDoor code = Door code []

open :: Door Closed -> Door Open
open = note "opened"

close :: Door Open -> Door Closed
close = note "closed"

-- | Lock a door. It has to be closed first.
lock :: Door Closed -> Door Locked
lock = note "locked"

-- | Unlock a door, if the code is right. After that it's closed, and no longer locked.
unlock :: Int -> Door Locked -> Maybe (Door Closed)
unlock try door@(Door code _)
  | try == code = Just (note "unlocked" door)
  | otherwise = Nothing
