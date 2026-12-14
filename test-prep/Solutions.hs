module Solutions where

primes :: [Int]
primes = go [2..]
  where
    go [] = []
    go (x:xs) = x : go (filter (\y -> y `mod` x /= 0) xs)

twinPrimes :: [(Int, Int)]
-- [(2,3), (3,5), ...]
twinPrimes = filter (\(x,y) -> y - x == 2) $ primes `zip` tail primes

-- поток от триъгълни числа - zipWith

triangleNumbers :: [Int]
triangleNumbers = go 1 0
  where
    go n acc = let acc' = n + acc in acc' : go (n+1) acc'

triangleNumbers' :: [Int]
triangleNumbers' = zipWith (+) (0 : triangleNumbers') [1..]

-- triangleNumbers' = [0 + 1, 1 + 2, 3 + 3,...]

-- триъгълник на Паскал
-- числа на Хеминг

data Coin = Heads | Tails
  deriving (Show, Eq, Ord)

minFlips :: [Coin] -> Int
minFlips cs = numberOfTailsInFirstN
  where
    numberOfHeads = length $ filter (== Heads) cs
    firstN = take numberOfHeads cs
    numberOfTailsInFirstN = length $ filter (== Tails) firstN
