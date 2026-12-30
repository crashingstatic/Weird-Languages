{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A03.Ex08Spreadsheet
import qualified Data.Map as Map
import TestKit

main :: IO ()
main = exercise $ do
  it "values of an empty sheet" $ Map.toList (values Map.empty) `shouldBe` []
  it "values of cells that only hold numbers" $
    Map.toList (values (Map.fromList [("a", const 7), ("b", const 2)])) `shouldBe` [("a", 7), ("b", 2)]
  it "values of the invoice" $
    Map.toList (values invoice) `shouldBe` [("count", 3), ("net", 60), ("price", 20), ("tax", 12), ("total", 72)]
  it "an empty cell counts as 0" $
    Map.toList (values (Map.fromList [("sum", \cell -> cell "nothing here" + 5)])) `shouldBe` [("sum", 5)]
  it "each cell is computed once (otherwise this takes a trillion steps)" $
    Map.lookup "c40" (values doubling) `shouldBe` Just (2 ^ (40 :: Int))
  it "a broken cell only breaks the cells that read it" $
    Map.lookup "total" (values (Map.insert "broken" (const (1 `div` 0)) invoice)) `shouldBe` Just 72
  it "whatIf changes the cells that depend on it" $ whatIf "count" 10 invoice "total" `shouldBe` 240
  it "whatIf can replace a formula" $ whatIf "tax" 0 invoice "total" `shouldBe` 60
  it "whatIf leaves other cells alone" $ whatIf "count" 10 invoice "price" `shouldBe` 20
  where
    invoice =
      Map.fromList
        [ ("total", \cell -> cell "net" + cell "tax"),
          ("tax", \cell -> cell "net" `div` 5),
          ("net", \cell -> cell "price" * cell "count"),
          ("price", const 20),
          ("count", const 3)
        ]
    doubling =
      Map.fromList
        (("c0", const 1) : [("c" ++ show n, \cell -> cell before + cell before) | n <- [1 .. 40 :: Int], let before = "c" ++ show (n - 1)])
