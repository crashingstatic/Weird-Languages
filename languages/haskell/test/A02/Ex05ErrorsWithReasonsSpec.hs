module Main (main) where

import A02.Ex05ErrorsWithReasons
import TestKit

main :: IO ()
main = exercise $ do
  it "numberFrom reads a number" $ numberFrom 0 10 "level" [("level", "7")] `shouldBe` Right 7
  it "numberFrom accepts both ends of the range" $
    map (\text -> numberFrom 0 10 "level" [("level", text)]) ["0", "10"] `shouldBe` [Right 0, Right 10]
  it "numberFrom names a missing setting" $ numberFrom 0 10 "level" [] `shouldBe` Left (Missing "level")
  it "numberFrom shows text that isn't a number" $
    numberFrom 0 10 "level" [("level", "7x")] `shouldBe` Left (NotANumber "level" "7x")
  it "numberFrom shows a number outside the range" $
    map (\text -> numberFrom 0 10 "level" [("level", text)]) ["-1", "11"]
      `shouldBe` [Left (OutOfRange "level" (-1)), Left (OutOfRange "level" 11)]
  it "readConfig with good settings, in any order" $
    readConfig [("workers", "8"), ("port", "443")] `shouldBe` Right Config {port = 443, workers = 8}
  it "readConfig ignores settings it doesn't know" $
    readConfig [("color", "red"), ("port", "80"), ("workers", "1")] `shouldBe` Right Config {port = 80, workers = 1}
  it "readConfig with a bad port" $
    readConfig [("port", "70000"), ("workers", "8")] `shouldBe` Left (OutOfRange "port" 70000)
  it "readConfig with a bad worker count" $
    readConfig [("port", "443"), ("workers", "many")] `shouldBe` Left (NotANumber "workers" "many")
  it "readConfig reports the port first when both are bad" $
    readConfig [("workers", "0")] `shouldBe` Left (Missing "port")
