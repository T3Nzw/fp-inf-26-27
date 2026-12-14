module Example1 where

import State

-- put, modify, get, evalState, execState

-- >>=, >>
deposit :: Double -> State Double ()
deposit n = modify (+ n)

withdraw :: Double -> State Double ()
withdraw n = modify (\balance -> if balance >= n then balance - n else balance)

bank :: Double -> Double
bank initialBalance = snd $ execState go initialBalance
 where
  go :: State Double ()
  go = do
    -- balance <- get
    -- put (balance + 15)

    -- modify (+ 20)

    deposit 15
    withdraw 20
    withdraw 10
    deposit 5
