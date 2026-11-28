module Main (main) where

import Greet (greet)
import System.Exit (exitFailure)

main :: IO ()
main = if greet "A" == "Hello, A" then putStrLn "ok" else exitFailure
