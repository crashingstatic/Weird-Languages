module Main (main) where

import A06.Ex02AndThen
import TestKit

main :: IO ()
main = exercise $ do
  it "Maybe: goes on when there's a value" $ (Just 8 `andThenMaybe` half) `shouldBe` Just 4
  it "Maybe: the next step can fail too" $ (Just 7 `andThenMaybe` half) `shouldBe` Nothing
  it "Maybe: stops at Nothing" $ (Nothing `andThenMaybe` half) `shouldBe` Nothing
  it "Maybe: three steps" $ (Just 24 `andThenMaybe` half `andThenMaybe` half `andThenMaybe` half) `shouldBe` Just 3
  it "Either: goes on when nothing went wrong" $ (Right 8 `andThenEither` halfOr "second") `shouldBe` Right 4
  it "Either: keeps the first problem" $
    (Right 7 `andThenEither` halfOr "first" `andThenEither` halfOr "second") `shouldBe` Left "first"
  it "list: goes on with every item" $ ([1, 2, 3] `andThenList` \n -> [n, 10 * n]) `shouldBe` [1, 10, 2, 20, 3, 30 :: Int]
  it "list: a step can give nothing" $ ([1 .. 6] `andThenList` \n -> [n | even n]) `shouldBe` [2, 4, 6 :: Int]
  it "fullBoxes uses the preferred size" $ fullBoxes catalog "mug" 20 `shouldBe` Just 3
  it "fullBoxes stops at any step that fails" $
    [fullBoxes catalog item 20 | item <- ["poster", "rug", "lamp"]] `shouldBe` [Nothing, Nothing, Nothing]
  where
    half n = if even n then Just (n `div` 2) else Nothing :: Maybe Int
    halfOr problem n = if even n then Right (n `div` 2) else Left problem :: Either String Int
    catalog = [("mug", [6, 12]), ("poster", []), ("rug", [0, 4])]
