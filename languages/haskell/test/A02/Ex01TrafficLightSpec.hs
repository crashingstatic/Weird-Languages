module Main (main) where

import A02.Ex01TrafficLight
import TestKit

main :: IO ()
main = exercise $ do
  it "red is followed by green" $ next Red `shouldBe` Green
  it "green is followed by yellow" $ next Green `shouldBe` Yellow
  it "yellow is followed by red" $ next Yellow `shouldBe` Red
  it "three steps bring you back" $
    map (next . next . next) [Red, Yellow, Green] `shouldBe` [Red, Yellow, Green]
  it "previous" $ map previous [Red, Yellow, Green] `shouldBe` [Yellow, Green, Red]
  it "you can only go on green" $ map canGo [Red, Yellow, Green] `shouldBe` [False, False, True]
