module Fetch where

import Control.Concurrent.Async (Concurrently (..), runConcurrently)
import Network.HTTP.Simple (httpBS, parseRequest, getResponseBody)
import qualified Data.ByteString as BS

fetchLen :: String -> IO Int
fetchLen url = do
  req <- parseRequest url
  res <- httpBS req
  pure (BS.length (getResponseBody res))

fetchSequential :: IO (Int, Int, Int)
fetchSequential = do
  a <- fetchLen "https://httpbin.org/delay/2"
  b <- fetchLen "https://httpbin.org/delay/2"
  c <- fetchLen "https://httpbin.org/delay/2"
  pure (a, b, c)

fetchParallel :: IO (Int, Int, Int)
fetchParallel = runConcurrently $
  (,,)
    <$> Concurrently (fetchLen "https://httpbin.org/delay/2")
    <*> Concurrently (fetchLen "https://httpbin.org/delay/2")
    <*> Concurrently (fetchLen "https://httpbin.org/delay/2")
