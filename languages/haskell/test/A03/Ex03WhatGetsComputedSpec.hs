module Main (main) where

import A03.Ex03WhatGetsComputed
import TestKit

main :: IO ()
main = exercise $ do
  it "myIf True picks the first" $ myIf True 'a' 'b' `shouldBe` 'a'
  it "myIf False picks the second" $ myIf False 'a' 'b' `shouldBe` 'b'
  it "myIf never touches the other one" $
    (myIf True 'a' undefined, myIf False undefined 'b') `shouldBe` ('a', 'b')
  it "allTrue when they all are" $ allTrue [True, True, True] `shouldBe` True
  it "allTrue when the last one isn't" $ allTrue [True, True, False] `shouldBe` False
  it "allTrue doesn't look past the first False" $ allTrue [True, False, undefined] `shouldBe` False
  it "allTrue can stop on an endless list" $ allTrue (map (< 1000) [1 ..]) `shouldBe` False
  it "percent" $ percent 30 120 `shouldBe` 25
  it "percent of nothing doesn't divide by zero" $ percent 0 0 `shouldBe` 0
