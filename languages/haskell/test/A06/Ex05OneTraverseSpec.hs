module Main (main) where

import A02.Ex06ValidPortsOnly (portNumber)
import A03.Ex09TreeOfChoices (Tree (..))
import A06.Ex05OneTraverse
import Data.IORef
import TestKit

main :: IO ()
main = exercise $ do
  it "traverse for a tree keeps the shape" $ traverse (\n -> Just (n * 2)) tree `shouldBe` Just (Fork (Leaf 2) (Fork Dead (Leaf 4)))
  it "traverse for a tree fails if one answer does" $ traverse (\n -> if n > 1 then Just n else Nothing) tree `shouldBe` Nothing
  it "traverse for a tree goes from left to right" $ do
    seen <- newIORef []
    _ <- traverse (\n -> modifyIORef seen (++ [n])) tree
    order <- readIORef seen
    order `shouldBe` [1, 2]
  it "allPorts with good numbers" $ fmap (map portNumber) (allPorts [80, 443]) `shouldBe` Just [80, 443]
  it "allPorts with a bad one" $ allPorts [80, 0, 443] `shouldBe` Nothing
  it "allPorts with none" $ allPorts [] `shouldBe` Just []
  it "lookupAll finds everything, in the order you asked" $ lookupAll table ["b", "a", "b"] `shouldBe` Right [2, 1, 2]
  it "lookupAll names the first one that's missing" $ lookupAll table ["a", "x", "y"] `shouldBe` Left "x"
  it "numberedFrom for a list" $ numberedFrom 5 "abc" `shouldBe` [(5, 'a'), (6, 'b'), (7, 'c')]
  it "numberedFrom for your tree" $ numberedFrom 1 tree `shouldBe` Fork (Leaf (1, 1)) (Fork Dead (Leaf (2, 2)))
  it "numberedFrom for a Maybe" $ numberedFrom 9 (Just 'x') `shouldBe` Just (9, 'x')
  it "totalLength reads each file once, in order" $ do
    asked <- newIORef []
    total <- totalLength (\path -> modifyIORef asked (++ [path]) >> pure (path ++ "!")) ["ab", "cdef", ""]
    paths <- readIORef asked
    (total, paths) `shouldBe` (9, ["ab", "cdef", ""])
  where
    tree = Fork (Leaf 1) (Fork Dead (Leaf 2)) :: Tree Int
    table = [("a", 1), ("b", 2)] :: [(String, Int)]
