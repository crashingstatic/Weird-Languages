module Main (main) where

import A02.Ex06ValidPortsOnly
import CompileKit
import TestKit

main :: IO ()
main = exercise $ do
  it "accepts 1, 443 and 65535" $
    map (fmap portNumber . makePort) [1, 443, 65535] `shouldBe` [Just 1, Just 443, Just 65535]
  it "refuses -1, 0 and 65536" $
    map (fmap portNumber . makePort) [-1, 0, 65536] `shouldBe` [Nothing, Nothing, Nothing]
  it "the port after 443 is 444" $ after 443 `shouldBe` Just 444
  it "there is no port after 65535" $ after 65535 `shouldBe` Nothing
  it "GHC lets another module use makePort" $
    compiles ["import A02.Ex06ValidPortsOnly", "port :: Maybe Port", "port = makePort 443"]
  it "GHC stops another module from forging a port" $
    isRejected "GHC-01928" ["import A02.Ex06ValidPortsOnly", "port :: Port", "port = Port 99999"]
  where
    after n = case makePort n of
      Nothing -> Nothing
      Just port -> fmap portNumber (nextPort port)
