module KthSmallest where

import Data.Maybe (isJust)

data BinTree a = Empty | Node a (BinTree a) (BinTree a)

-- DSL, domain specific language

kthSmallest :: Ord a => Int -> BinTree a -> Maybe a
kthSmallest k tree = fst $ go tree k
 where
  -- State Int (Maybe a)
  go :: Ord a => BinTree a -> Int -> (Maybe a, Int)
  go Empty k = (Nothing, k)
  go (Node root _ _) 0 = (Just root, 0)
  go (Node root left right) k
    | isJust res = result
    | otherwise =
        if kMinus1 == 0
          then (Just root, kMinus1)
          else go right kMinus1
   where
    result@(res, k') = go left k
    kMinus1 = k' - 1

{-
  do
    moveUp
    moveDown
    ...
-}
