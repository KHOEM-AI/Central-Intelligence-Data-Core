-- wcl: count lines, words and bytes (a small wc).
module Main (main) where

import Control.Exception (IOException, try)
import qualified Data.ByteString as B
import Data.Word (Word8)
import System.Environment (getArgs)
import System.Exit (ExitCode (..), exitWith)
import System.IO

usage :: String
usage =
  unlines
    [ "usage: wcl [-l] [-w] [-c] [FILE]"
    , "  -l  count lines"
    , "  -w  count words"
    , "  -c  count bytes"
    , "  -h  show this help"
    , "With no option all three counts are printed."
    , "FILE defaults to standard input (\"-\" also means standard input)."
    ]

data Opts = Opts
  { optL :: Bool
  , optW :: Bool
  , optC :: Bool
  , optPath :: Maybe FilePath
  }

data Parse = Help | Bad String

parse :: [String] -> Opts -> Either Parse Opts
parse [] o = Right o
parse (a : as) o
  | a == "-h" || a == "--help" = Left Help
  | a == "-l" = parse as o {optL = True}
  | a == "-w" = parse as o {optW = True}
  | a == "-c" = parse as o {optC = True}
  | length a > 1 && head a == '-' = Left (Bad ("unknown option " ++ a))
  | Just _ <- optPath o = Left (Bad "too many arguments")
  | otherwise = parse as o {optPath = Just a}

-- lines, words, bytes, currently inside a word?
data Counts = Counts !Int !Int !Int !Bool

isSpaceByte :: Word8 -> Bool
isSpaceByte b = b == 32 || (b >= 9 && b <= 13)

step :: Counts -> Word8 -> Counts
step (Counts l w c inWord) b =
  Counts
    (if b == 10 then l + 1 else l)
    (if not sp && not inWord then w + 1 else w)
    (c + 1)
    (not sp)
  where
    sp = isSpaceByte b

main :: IO ()
main = do
  args <- getArgs
  case parse args (Opts False False False Nothing) of
    Left Help -> putStr usage
    Left (Bad msg) -> do
      hPutStrLn stderr ("error: " ++ msg)
      hPutStr stderr usage
      exitWith (ExitFailure 2)
    Right o -> run o

run :: Opts -> IO ()
run o = do
  let path = maybe "" id (optPath o)
      useStdin = maybe True (== "-") (optPath o)
      (wl, ww, wc) =
        if optL o || optW o || optC o
          then (optL o, optW o, optC o)
          else (True, True, True)
  r <- try (if useStdin then B.hGetContents stdin else B.readFile path) :: IO (Either IOException B.ByteString)
  case r of
    Left _ -> do
      hPutStrLn stderr ("error: cannot read " ++ (if useStdin then "standard input" else path))
      exitWith (ExitFailure 1)
    Right bs -> do
      let Counts l w c _ = B.foldl' step (Counts 0 0 0 False) bs
          parts = [show l | wl] ++ [show w | ww] ++ [show c | wc] ++ [path | not useStdin]
      putStrLn (unwords parts)
