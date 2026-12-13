module Main (main) where

import Control.DeepSeq (NFData, deepseq)
import Data.Time.Clock (NominalDiffTime, diffUTCTime, getCurrentTime)
import Fetch (fetchSequential, fetchParallel)
import Control.Monad (void)
import Control.Concurrent.Async (concurrently)

benchmark :: NFData r => String -> IO r -> IO NominalDiffTime
benchmark label iores = do
  start <- getCurrentTime
  res <- iores
  res `deepseq` pure ()
  end <- getCurrentTime
  let elapsed = diffUTCTime end start
  putStrLn $ label <> ": " <> show elapsed
  pure elapsed

main :: IO ()
main = do
  let a1 = benchmark "\tsequential" fetchSequential
  let a2 = benchmark "\tparallel" fetchParallel

  putStrLn "Sequentially ["
  void $ a1 >> a2
  putStrLn "]"

  putStrLn "Concurrently ["
  void $ concurrently a1 a2
  putStrLn "]"
